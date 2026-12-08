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

interface

uses
  System.Generics.Collections,
  System.SyncObjs,
  EntitiesU;

type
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

    function GetAll(const AFilter: TTodoFilter;
      const ASearch: String): TObjectList<TTodo>;

    function GetPage(const AFilter: TTodoFilter;
      const ASearch: String; const APage, APageSize: Integer;
      out AHasMore: Boolean): TObjectList<TTodo>;

    function Find(const AID: Integer): TTodo;

    function Update(const ATodo: TTodo): Boolean;

    function Add(const ATitle: String): Integer;

    function Toggle(const AID: Integer): TTodo;

    function Delete(const AID: Integer): Boolean;

    function ActiveCount: Integer;
  end;

function TodoRepository: TTodoRepository;

implementation

uses
  System.SysUtils,
  System.StrUtils;

var
  gTodoRepository: TTodoRepository = nil;

function TodoRepository: TTodoRepository;
begin
  Result := gTodoRepository;
end;

constructor TTodoRepository.Create;
begin
  inherited Create;
  fLock := TCriticalSection.Create;
  fItems := TObjectList<TTodo>.Create(True);
  fNextID := 0;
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
  Result.DueDate := ASource.DueDate;
end;

function TTodoRepository.GetAll(const AFilter: TTodoFilter;
  const ASearch: String): TObjectList<TTodo>;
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
      if lKeep and (ASearch <> '') then
        lKeep := ContainsText(lTodo.Title, ASearch);
      if lKeep then
        Result.Add(CloneOf(lTodo));
    end;
  finally
    fLock.Leave;
  end;
end;

function TTodoRepository.GetPage(const AFilter: TTodoFilter;
  const ASearch: String; const APage, APageSize: Integer;
  out AHasMore: Boolean): TObjectList<TTodo>;
var
  lAll: TObjectList<TTodo>;
  lStart, lEnd, I: Integer;
begin
  Result := TObjectList<TTodo>.Create(True);
  AHasMore := False;
  lAll := GetAll(AFilter, ASearch);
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

function TTodoRepository.Find(const AID: Integer): TTodo;
var
  lTodo: TTodo;
begin
  Result := nil;
  fLock.Enter;
  try
    for lTodo in fItems do
      if lTodo.ID = AID then
        Exit(CloneOf(lTodo));
  finally
    fLock.Leave;
  end;
end;

function TTodoRepository.Update(const ATodo: TTodo): Boolean;
var
  lTodo: TTodo;
begin
  Result := False;
  fLock.Enter;
  try
    for lTodo in fItems do
      if lTodo.ID = ATodo.ID then
      begin
        lTodo.Title := ATodo.Title;
        lTodo.DueDate := ATodo.DueDate;
        lTodo.Done := ATodo.Done;
        Exit(True);
      end;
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
