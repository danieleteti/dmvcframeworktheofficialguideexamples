// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit AuthorsProcessorU;

interface

uses
  MVCFramework,
  MVCFramework.ActiveRecord;

type
  TAuthorsProcessor = class(TInterfacedObject, IMVCEntityProcessor)
  public
    procedure GetEntities(const Context: TWebContext;
      const Renderer: TMVCRenderer; const entityname: string;
      var Handled: Boolean);
    procedure GetEntity(const Context: TWebContext;
      const Renderer: TMVCRenderer; const entityname: string;
      const id: string; var Handled: Boolean);
    procedure CreateEntity(const Context: TWebContext;
      const Renderer: TMVCRenderer; const entityname: string;
      var Handled: Boolean);
    procedure UpdateEntity(const Context: TWebContext;
      const Renderer: TMVCRenderer; const entityname: string;
      const id: string; var Handled: Boolean);
    procedure DeleteEntity(const Context: TWebContext;
      const Renderer: TMVCRenderer; const entityname: string;
      const id: string; var Handled: Boolean);
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Commons,
  EntitiesU;

procedure TAuthorsProcessor.GetEntities(const Context: TWebContext;
  const Renderer: TMVCRenderer; const entityname: string;
  var Handled: Boolean);
begin
  Handled := False;
end;

procedure TAuthorsProcessor.GetEntity(const Context: TWebContext;
  const Renderer: TMVCRenderer; const entityname: string;
  const id: string; var Handled: Boolean);
begin
  Handled := False;
end;

procedure TAuthorsProcessor.CreateEntity(const Context: TWebContext;
  const Renderer: TMVCRenderer; const entityname: string;
  var Handled: Boolean);
begin
  Handled := False;
end;

procedure TAuthorsProcessor.UpdateEntity(const Context: TWebContext;
  const Renderer: TMVCRenderer; const entityname: string;
  const id: string; var Handled: Boolean);
begin
  Handled := False;
end;

procedure TAuthorsProcessor.DeleteEntity(const Context: TWebContext;
  const Renderer: TMVCRenderer; const entityname: string;
  const id: string; var Handled: Boolean);
var
  lAuthorID: Int64;
  lBooks: Int64;
begin
  if not TryStrToInt64(id, lAuthorID) then
    raise EMVCException.Create(HTTP_STATUS.BadRequest,
      'An author id is an integer');
  lBooks := TMVCActiveRecord.Count<TBook>(
    Format('eq(authorId,%d)', [lAuthorID]));
  if lBooks > 0 then
    raise EMVCException.CreateFmt(HTTP_STATUS.Conflict,
      'Author %d still has %d book(s): reassign or delete them first',
      [lAuthorID, lBooks]);
  Handled := False;
end;

end.
