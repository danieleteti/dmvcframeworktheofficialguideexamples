// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.TodoU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  System.Generics.Collections,
  TodoRepositoryU,
  EntitiesU;

type
  [MVCPath('/web')]
  TTodoController = class(TMVCController)
  protected
    procedure OnBeforeAction(Context: TWebContext;
      const AActionName: string; var Handled: Boolean); override;

    // Shared rendering: turn the current filter into a ViewData list
    // (first page only) and render either the full page or just the
    // list fragment, depending on whether HTMX asked for it.
    function RenderList(const AFilter: TTodoFilter): String;

    // Loads one page of rows into ViewData and tells the template
    // whether to emit the infinite-scroll sentinel.
    procedure LoadPageData(const AFilter: TTodoFilter;
      const APage: Integer);
  public
    // Full page on a normal browser hit, list fragment on an HTMX
    // request: same data, the ispage flag decides how much chrome the
    // template wraps around it.
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Index: String;

    // The filter buttons (all / active / completed) land here with
    // page=1. The infinite-scroll sentinel comes back here too, with
    // page=2, 3, ... and gets just the next slice of rows.
    [MVCPath('/todos')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function ListTodos(
      [MVCFromQueryString('filter', 'all')] AFilter: String;
      [MVCFromQueryString('page', 1)] APage: Integer): String;

    // Add a todo from the form. On invalid input we return the form
    // fragment with inline errors instead of touching the store.
    [MVCPath('/todos')]
    [MVCHTTPMethod([httpPOST])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function AddTodo(
      [MVCFromContentField('title')] ATitle: String): String;

    // Flip the done flag and swap the single row back in.
    [MVCPath('/todos/($AID)/toggle')]
    [MVCHTTPMethod([httpPUT])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function ToggleTodo(AID: Integer): String;

    // Delete a todo. We return an empty body so HTMX swaps the row
    // away, and we ask the client to refresh the active-count badge.
    [MVCPath('/todos/($AID)')]
    [MVCHTTPMethod([httpDELETE])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function DeleteTodo(AID: Integer): String;

    // Tiny fragment with the active-count text. The badge reloads it
    // on the todoChanged event after a toggle or a delete.
    [MVCPath('/todos/count')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function CountTodos: String;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils,
  MVCFramework.HTMX,
  MVCFramework.ValidationEngine;

const
  // Small on purpose, so infinite scroll kicks in with the seed data.
  PAGE_SIZE = 6;

function FilterFromString(const AValue: String): TTodoFilter;
begin
  if SameText(AValue, 'active') then
    Result := tfActive
  else if SameText(AValue, 'completed') then
    Result := tfCompleted
  else
    Result := tfAll;
end;

function FilterToString(const AFilter: TTodoFilter): String;
begin
  case AFilter of
    tfActive: Result := 'active';
    tfCompleted: Result := 'completed';
  else
    Result := 'all';
  end;
end;

{ TTodoController }

procedure TTodoController.OnBeforeAction(Context: TWebContext;
  const AActionName: string; var Handled: Boolean);
begin
  inherited;
  // Global ViewData consumed by the templates on every render.
  ViewData['app_name'] := 'HtmxTodo';
  ViewData['dmvc_version'] := DMVCFRAMEWORK_VERSION;
  ViewData['current_year'] := YearOf(Now);
  ViewData['page_id'] := 'todo';
  // Defaults so the form template can render cleanly on a fresh page.
  ViewData['title_value'] := '';
  ViewData['title_error'] := '';
end;

procedure TTodoController.LoadPageData(const AFilter: TTodoFilter;
  const APage: Integer);
var
  lHasMore: Boolean;
begin
  ViewData['todos'] :=
    TodoRepository.GetPage(AFilter, APage, PAGE_SIZE, lHasMore);
  ViewData['filter'] := FilterToString(AFilter);
  ViewData['active_count'] := TodoRepository.ActiveCount;
  ViewData['page'] := APage;
  ViewData['next_page'] := APage + 1;
  ViewData['has_more'] := lHasMore;
end;

function TTodoController.RenderList(const AFilter: TTodoFilter): String;
begin
  LoadPageData(AFilter, 1);

  // The ispage flag is what the templates honor. On a full-page request
  // it is True, so index.html pulls in the header/footer chrome. On an
  // HTMX request we render only the list fragment.
  if Context.Request.IsHTMX then
  begin
    ViewData['ispage'] := False;
    // Reflect the active filter in the browser's address bar, so a
    // refresh, a bookmark or the back button all land on this view.
    Context.Response.HXSetPushUrl(
      '/web/todos?filter=' + FilterToString(AFilter));
    Result := RenderView('todo/list');
  end
  else
  begin
    ViewData['ispage'] := True;
    Result := RenderView('todo/index');
  end;
end;

function TTodoController.Index: String;
begin
  Result := RenderList(tfAll);
end;

function TTodoController.ListTodos(
  [MVCFromQueryString('filter', 'all')] AFilter: String;
  [MVCFromQueryString('page', 1)] APage: Integer): String;
begin
  if APage <= 1 then
  begin
    // First page: the whole list block (or full page).
    Result := RenderList(FilterFromString(AFilter));
    Exit;
  end;
  // A later page comes from the infinite-scroll sentinel: just the
  // next slice of rows plus a fresh sentinel.
  LoadPageData(FilterFromString(AFilter), APage);
  ViewData['ispage'] := False;
  Result := RenderView('todo/page');
end;

function TTodoController.AddTodo(
  [MVCFromContentField('title')] ATitle: String): String;
var
  lTodo: TTodo;
  lErrors: TDictionary<string, string>;
begin
  // Validate the typed title with the same engine the REST layer
  // uses for [MVCFromBody]. We drive it by hand here because the
  // input arrived as a form field, not as a JSON body.
  // Browsers encode form spaces as '+' in an
  // application/x-www-form-urlencoded body, so turn them back into
  // spaces before we store the title.
  ATitle := ATitle.Replace('+', ' ');

  lTodo := TTodo.Create;
  try
    lTodo.Title := ATitle.Trim;
    if not TMVCValidationEngine.Validate(lTodo, lErrors) then
    begin
      try
        ViewData['ispage'] := False;
        ViewData['title_value'] := ATitle;
        ViewData['title_error'] := lErrors['Title'];
        // 422 keeps the semantics honest. We also retarget the swap
        // to the form wrapper, because the form's default target is
        // the list. The form fragment comes back with the error.
        Context.Response.StatusCode :=
          HTTP_STATUS.UnprocessableEntity;
        Context.Response.HXSetRetarget('#todo-form-wrapper');
        Context.Response.HXSetReswap(soInnerHTML);
        Result := RenderView('todo/form');
      finally
        lErrors.Free;
      end;
      Exit;
    end;
    TodoRepository.Add(lTodo.Title);
  finally
    lTodo.Free;
  end;

  // Success: render the refreshed first page and refresh the badge.
  Context.Response.HXTriggerClientEvent('todoChanged');
  LoadPageData(tfAll, 1);
  ViewData['ispage'] := False;
  Result := RenderView('todo/list');
end;

function TTodoController.ToggleTodo(AID: Integer): String;
var
  lTodo: TTodo;
begin
  lTodo := TodoRepository.Toggle(AID);
  if lTodo = nil then
  begin
    Context.Response.StatusCode := HTTP_STATUS.NotFound;
    Exit('');
  end;
  // Refresh the active-count badge on the same response.
  Context.Response.HXTriggerClientEvent('todoChanged');
  ViewData['todo'] := lTodo;
  ViewData['ispage'] := False;
  Result := RenderView('todo/row');
end;

function TTodoController.DeleteTodo(AID: Integer): String;
begin
  TodoRepository.Delete(AID);
  // Empty body + outerHTML swap on the row = the row disappears.
  Context.Response.HXTriggerClientEvent('todoChanged');
  Result := '';
end;

function TTodoController.CountTodos: String;
begin
  Result := Format('%d item(s) left', [TodoRepository.ActiveCount]);
end;

end.
