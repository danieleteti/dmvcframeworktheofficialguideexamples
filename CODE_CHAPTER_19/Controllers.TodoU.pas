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
  private
    fTodos: TObjectList<TTodo>;
    function RenderEditForm(AModel, AErrors: TObject;
      const AID: Integer): String;
  protected
    procedure OnBeforeAction(Context: TWebContext;
      const AActionName: string; var Handled: Boolean); override;

    function RenderList(const AFilter: TTodoFilter;
      const ASearch: String): String;

    procedure LoadPageData(const AFilter: TTodoFilter;
      const ASearch: String; const APage: Integer);
  public
    destructor Destroy; override;

    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Index: String;

    [MVCPath('/todos')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function ListTodos(
      [MVCFromQueryString('filter', 'all')] AFilter: String;
      [MVCFromQueryString('page', 1)] APage: Integer;
      [MVCFromQueryString('q', '')] ASearch: String): String;

    [MVCPath('/todos')]
    [MVCHTTPMethod([httpPOST])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function AddTodo(
      [MVCFromContentField('title')] ATitle: String): String;

    [MVCPath('/todos/($AID)/toggle')]
    [MVCHTTPMethod([httpPUT])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function ToggleTodo(AID: Integer): String;

    [MVCPath('/todos/($AID)')]
    [MVCHTTPMethod([httpDELETE])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function DeleteTodo(AID: Integer): String;

    [MVCPath('/todos/count')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function CountTodos: String;

    [MVCPath('/todos/($AID:int)/edit')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function EditTodo(AID: Integer): String;

    [MVCPath('/todos/($AID:int)/edit')]
    [MVCHTTPMethod([httpPOST])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function SaveTodo(AID: Integer): IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils,
  System.NetEncoding,
  MVCFramework.HTMX,
  MVCFramework.ValidationEngine;

const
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

procedure ReadTodo(ATodo: TTodo;
  const AFields, AErrors: TDictionary<String, String>);

  function Field(const AName: String): String;
  begin
    if not AFields.TryGetValue(AName, Result) then
      Result := '';
  end;

var
  lDue: TDateTime;
  lErrors: TDictionary<String, String>;
  lPair: TPair<String, String>;
begin
  ATodo.Title := Field('title').Trim;
  if Field('duedate') = '' then
    ATodo.DueDate.Clear
  else if TryISO8601ToDate(Field('duedate'), lDue, True) then
    ATodo.DueDate := DateOf(lDue)
  else
    AErrors.AddOrSetValue('duedate', 'Enter a valid date');
  ATodo.Done := SameText(Field('done'), 'true');

  if not TMVCValidationEngine.Validate(ATodo, lErrors) then
    try
      for lPair in lErrors do
        if not AErrors.ContainsKey(LowerCase(lPair.Key)) then
          AErrors.Add(LowerCase(lPair.Key), lPair.Value);
    finally
      lErrors.Free;
    end;
end;

destructor TTodoController.Destroy;
begin
  fTodos.Free;
  inherited;
end;

procedure TTodoController.OnBeforeAction(Context: TWebContext;
  const AActionName: string; var Handled: Boolean);
begin
  inherited;
  ViewData['app_name'] := 'HtmxTodo';
  ViewData['dmvc_version'] := DMVCFRAMEWORK_VERSION;
  ViewData['current_year'] := YearOf(Now);
  ViewData['page_id'] := 'todo';
  ViewData['title_value'] := '';
  ViewData['title_error'] := '';
end;

procedure TTodoController.LoadPageData(const AFilter: TTodoFilter;
  const ASearch: String; const APage: Integer);
var
  lHasMore: Boolean;
begin
  fTodos.Free;
  fTodos := TodoRepository.GetPage(AFilter, ASearch, APage, PAGE_SIZE,
    lHasMore);
  ViewData['todos'] := fTodos;
  ViewData['filter'] := FilterToString(AFilter);
  ViewData['q'] := ASearch;
  ViewData['active_count'] := TodoRepository.ActiveCount;
  ViewData['page'] := APage;
  ViewData['next_page'] := APage + 1;
  ViewData['has_more'] := lHasMore;
end;

function TTodoController.RenderList(const AFilter: TTodoFilter;
  const ASearch: String): String;
var
  lURL: String;
begin
  LoadPageData(AFilter, ASearch, 1);
  ViewData['query'] := Context.Request.QueryParams;

  Context.Response.SetCustomHeader('Vary', 'HX-Request');

  if Context.Request.IsHTMX and not Context.Request.HXIsBoosted and
    not Context.Request.HXIsHistoryRestoreRequest then
  begin
    ViewData['ispage'] := False;
    lURL := '/web/todos?filter=' + FilterToString(AFilter);
    if ASearch <> '' then
      lURL := lURL + '&q=' + TNetEncoding.URL.Encode(ASearch);
    Context.Response.HXSetPushUrl(lURL);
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
  Result := RenderList(tfAll, '');
end;

function TTodoController.ListTodos(
  [MVCFromQueryString('filter', 'all')] AFilter: String;
  [MVCFromQueryString('page', 1)] APage: Integer;
  [MVCFromQueryString('q', '')] ASearch: String): String;
begin
  if APage <= 1 then
  begin
    Result := RenderList(FilterFromString(AFilter), ASearch);
    Exit;
  end;
  LoadPageData(FilterFromString(AFilter), ASearch, APage);
  ViewData['ispage'] := False;
  Result := RenderView('todo/page');
end;

function TTodoController.AddTodo(
  [MVCFromContentField('title')] ATitle: String): String;
var
  lTodo: TTodo;
  lErrors: TDictionary<string, string>;
begin
  lTodo := TTodo.Create;
  try
    lTodo.Title := ATitle.Trim;
    if not TMVCValidationEngine.Validate(lTodo, lErrors) then
    begin
      try
        ViewData['ispage'] := False;
        ViewData['title_value'] := ATitle;
        ViewData['title_error'] := lErrors['Title'];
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

  Context.Response.HXTriggerClientEvent('todoChanged');
  LoadPageData(tfAll, '', 1);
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
  try
    Context.Response.HXTriggerClientEvent('todoChanged');
    ViewData['todo'] := lTodo;
    ViewData['ispage'] := False;
    Result := RenderView('todo/row');
  finally
    lTodo.Free;
  end;
end;

function TTodoController.DeleteTodo(AID: Integer): String;
begin
  TodoRepository.Delete(AID);
  Context.Response.HXTriggerClientEvent('todoChanged');
  Result := '';
end;

function TTodoController.CountTodos: String;
begin
  Result := Format('%d item(s) left', [TodoRepository.ActiveCount]);
end;

function TTodoController.RenderEditForm(AModel, AErrors: TObject;
  const AID: Integer): String;
begin
  ViewData['formModel'] := AModel;
  if AErrors <> nil then
    ViewData['formErrors'] := AErrors;
  ViewData['form_action'] := Format('/web/todos/%d/edit', [AID]);
  Result := RenderView('todo/edit');
end;

function TTodoController.EditTodo(AID: Integer): String;
var
  lTodo: TTodo;
begin
  lTodo := TodoRepository.Find(AID);
  if lTodo = nil then
    raise EMVCException.Create(HTTP_STATUS.NotFound, 'Todo not found');
  try
    Result := RenderEditForm(lTodo, nil, AID);
  finally
    lTodo.Free;
  end;
end;

function TTodoController.SaveTodo(AID: Integer): IMVCResponse;
var
  lTodo: TTodo;
  lErrors: TDictionary<String, String>;
  lPage: TMVCHTMLResponse;
begin
  lTodo := TodoRepository.Find(AID);
  if lTodo = nil then
    raise EMVCException.Create(HTTP_STATUS.NotFound, 'Todo not found');
  lErrors := TDictionary<String, String>.Create;
  try
    ReadTodo(lTodo, Context.Request.ContentFields, lErrors);
    if lErrors.Count = 0 then
    begin
      TodoRepository.Update(lTodo);
      Exit(RedirectResponse('/web'));
    end;
    lPage := TMVCHTMLResponse.Create;
    Result := lPage;
    lPage.StatusCode := HTTP_STATUS.UnprocessableEntity;
    lPage.HTMLBody := RenderEditForm(Context.Request.ContentFields,
      lErrors, AID);
  finally
    lErrors.Free;
    lTodo.Free;
  end;
end;

end.
