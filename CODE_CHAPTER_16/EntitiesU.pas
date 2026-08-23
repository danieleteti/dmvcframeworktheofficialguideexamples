// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EntitiesU;

interface

type
  // A plain Delphi class. A JSON-RPC method can return one of these
  // directly: the framework serializes any TObject descendant as a
  // JSON object in the "result" member.
  THero = class
  private
    fAlias: String;
    fRealName: String;
    fAppearances: Integer;
  public
    property Alias: String read fAlias write fAlias;
    property RealName: String read fRealName write fRealName;
    property Appearances: Integer read fAppearances
      write fAppearances;
    constructor Create(const aAlias, aRealName: String;
      const aAppearances: Integer);
  end;

implementation

constructor THero.Create(const aAlias, aRealName: String;
  const aAppearances: Integer);
begin
  inherited Create;
  fAlias := aAlias;
  fRealName := aRealName;
  fAppearances := aAppearances;
end;

end.
