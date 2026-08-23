// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit TodoRepositoryU;

// A tiny, thread-safe, in-memory store for the Todo case study.
// No database on purpose: the chapter is about the web tier, not
// persistence. A single critical section guards the list, because an
// Indy-direct server serves requests on many threads at once.

interface

uses
  System.Generics.Collections,
  System.SyncObjs,
  EntitiesU;

type
  // What "all / active / completed" means for the filter buttons.
  TTodoFilter = (tfAll, tfActive, tfCompleted);

  TTodoRepository = class
  private
    fLock: TCriticalSection;
    fItems: TObjectList<TTodo>;
    fNextID: Integer;
    function CloneOf(const ASource: TTodo): TTodo;
  public
    constructor Create;
    destructor Destroy; override;

    // Returns a fresh, caller-owned list of clones that match the
    // filter. Cloning means the caller can hand the list to the view
    // engine (which frees it) without touching the live store.
    function GetAll(const AFilter: TTodoFilter): TObjectList<TTodo>;

    // Like GetAll, but only the rows of one page (1-based). Sets
    // AHasMore to True when at least one more page exists, so the view
    // knows whether to emit the infinite-scroll sentinel.
    function GetPage(const AFilter: TTodoFilter;
      const APage, APageSize: Integer;
      out AHasMore: Boolean): TObjectList<TTodo>;

    // Adds a todo and returns its new ID.
    function Add(const ATitle: String): Integer;

    // Flips the done flag; returns a clone of the updated todo, or nil.
    function Toggle(const AID: Integer): TTodo;

    // Removes a todo; returns True if something was removed.
    function Delete(const AID: Integer): Boolean;

    // Counts the items still to do (used by the footer badge).
    function ActiveCount: Integer;
  end;

// One shared instance for the whole process.
function TodoRepository: TTodoRepository;

implementation

uses
  System.SysUtils;

var
  gTodoRepository: TTodoRepository = nil;

function TodoRepository: TTodoRepository;
begin
  Result := gTodoRepository;
end;

{ TTodoRepository }

constructor TTodoRepository.Create;
begin
  inherited Create;
  fLock := TCriticalSection.Create;
  fItems := TObjectList<TTodo>.Create(True);
  fNextID := 0;
  // Seed enough rows that the first page is not empty and infinite
  // scroll has something to fetch. Names follow the book convention:
  // Daniele, Bruce, Peter, Scott, Tony, Steve, Natasha, Wanda.
  Add('Welcome Daniele to the team');
  Add('Review Bruce''s pull request');
  Add('Call Peter about the demo');
  Add('Ship Scott the release notes');
  Add('Email Tony the invoice');
  Add('Brief Steve on the roadmap');
  Add('Pair with Natasha on tests');
  Add('Plan the sprint with Wanda');
  Add('Update the changelog');
  Add('Tag the release candidate');
  Add('Reply to the forum thread');
  Add('Renew the TLS certificate');
  Add('Back up the demo database');
  Add('Sketch the next chapter');
end;

destructor TTodoRepository.Destroy;
begin
  fItems.Free;
  fLock.Free;
  inherited;
end;

function TTodoRepository.CloneOf(const ASource: TTodo): TTodo;
begin
  Result := TTodo.Create;
  Result.ID := ASource.ID;
  Result.Title := ASource.Title;
  Result.Done := ASource.Done;
end;

function TTodoRepository.GetAll(
  const AFilter: TTodoFilter): TObjectList<TTodo>;
var
  lTodo: TTodo;
  lKeep: Boolean;
begin
  Result := TObjectList<TTodo>.Create(True);
  fLock.Enter;
  try
    for lTodo in fItems do
    begin
      case AFilter of
        tfActive: lKeep := not lTodo.Done;
        tfCompleted: lKeep := lTodo.Done;
      else
        lKeep := True;
      end;
      if lKeep then
        Result.Add(CloneOf(lTodo));
    end;
  finally
    fLock.Leave;
  end;
end;

function TTodoRepository.GetPage(const AFilter: TTodoFilter;
  const APage, APageSize: Integer;
  out AHasMore: Boolean): TObjectList<TTodo>;
var
  lAll: TObjectList<TTodo>;
  lStart, lEnd, I: Integer;
begin
  Result := TObjectList<TTodo>.Create(True);
  AHasMore := False;
  // GetAll already clones and filters under the lock; we just take a
  // window of it. The list is small, so paging in memory is fine.
  lAll := GetAll(AFilter);
  try
    lStart := (APage - 1) * APageSize;
    lEnd := lStart + APageSize - 1;
    if lEnd > lAll.Count - 1 then
      lEnd := lAll.Count - 1;
    for I := lStart to lEnd do
      Result.Add(CloneOf(lAll[I]));
    AHasMore := lAll.Count > (lEnd + 1);
  finally
    lAll.Free;
  end;
end;

function TTodoRepository.Add(const ATitle: String): Integer;
var
  lTodo: TTodo;
begin
  fLock.Enter;
  try
    Inc(fNextID);
    lTodo := TTodo.Create;
    lTodo.ID := fNextID;
    lTodo.Title := ATitle.Trim;
    lTodo.Done := False;
    fItems.Add(lTodo);
    Result := lTodo.ID;
  finally
    fLock.Leave;
  end;
end;

function TTodoRepository.Toggle(const AID: Integer): TTodo;
var
  lTodo: TTodo;
begin
  Result := nil;
  fLock.Enter;
  try
    for lTodo in fItems do
      if lTodo.ID = AID then
      begin
        lTodo.Done := not lTodo.Done;
        Exit(CloneOf(lTodo));
      end;
  finally
    fLock.Leave;
  end;
end;

function TTodoRepository.Delete(const AID: Integer): Boolean;
var
  I: Integer;
begin
  Result := False;
  fLock.Enter;
  try
    for I := 0 to fItems.Count - 1 do
      if fItems[I].ID = AID then
      begin
        fItems.Delete(I);
        Exit(True);
      end;
  finally
    fLock.Leave;
  end;
end;

function TTodoRepository.ActiveCount: Integer;
var
  lTodo: TTodo;
begin
  Result := 0;
  fLock.Enter;
  try
    for lTodo in fItems do
      if not lTodo.Done then
        Inc(Result);
  finally
    fLock.Leave;
  end;
end;

initialization

gTodoRepository := TTodoRepository.Create;

finalization

gTodoRepository.Free;

end.
