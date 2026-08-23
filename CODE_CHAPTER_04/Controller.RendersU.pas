// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controller.RendersU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  System.Generics.Collections,
  EntitiesU;

type
  [MVCPath('/api')]
  TRendersController = class(TMVCController)
  public
    // --- Objects and lists of objects ----------------------------------
    [MVCPath('/agents/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetAgent(const id: Integer): TAgent;

    [MVCPath('/agents')]
    [MVCHTTPMethod([httpGET])]
    function GetAgents: TObjectList<TAgent>;

    // --- CSV output with the three presets ------------------------------
    [MVCPath('/agents.csv')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_CSV)]
    function GetAgentsAsCSV(
      const [MVCFromQueryString('preset', 'default')] Preset: String): String;

    // --- Lists of simple types as the root response ---------------------
    [MVCPath('/skill-names')]
    [MVCHTTPMethod([httpGET])]
    function GetSkillNames: TMVCListOfString;

    [MVCPath('/clearance-levels')]
    [MVCHTTPMethod([httpGET])]
    function GetClearanceLevels: TMVCListOfInteger;

    // --- Controlling nulls (MVCSerializeNulls) --------------------------
    [MVCPath('/heroes/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetHero(const id: Integer): THero;

    // --- Breaking change 1: TGUID dashes vs braces ----------------------
    [MVCPath('/gadgets/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetGadget(const id: Integer): TGadget;

    // --- Breaking change 2: zero TDateTime vs NullableTDateTime ---------
    [MVCPath('/missions/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetMission(const id: Integer): TMission;

    // --- Socket-level streaming: declarative TMVCStreamedResponse -------
    [MVCPath('/agents/streamed')]
    [MVCHTTPMethod([httpGET])]
    function GetAgentsStreamed: TMVCStreamedResponse;

    // --- Socket-level streaming: explicit TMVCJSONArrayWriter -----------
    [MVCPath('/agents/jsonarray')]
    [MVCHTTPMethod([httpGET])]
    procedure StreamAgentsAsJSONArray;
  end;

implementation

uses
  System.SysUtils,
  System.Classes,
  System.DateUtils,
  Data.DB,
  FireDAC.Comp.Client,
  MVCFramework.Serializer.Commons,
  MVCFramework.SSE.Writer,
  MVCFramework.DataSet.Utils;

{ TRendersController }

function NewSkill(const AName: String; ALevel: Integer): TSkill;
begin
  Result := TSkill.Create;
  Result.Name := AName;
  Result.Level := ALevel;
end;

function TRendersController.GetAgent(const id: Integer): TAgent;
begin
  Result := TAgent.Create;
  Result.CodeName := 'Black Widow';
  Result.RealName := 'Natasha Romanoff';
  Result.PrimarySkill.Name := 'Espionage';
  Result.PrimarySkill.Level := 10;
  Result.OtherSkills.Add(NewSkill('Marksmanship', 9));
  Result.OtherSkills.Add(NewSkill('Hand-to-hand', 10));
end;

function TRendersController.GetAgents: TObjectList<TAgent>;
var
  lAgent: TAgent;
begin
  Result := TObjectList<TAgent>.Create(True);

  lAgent := TAgent.Create;
  lAgent.CodeName := 'Black Widow';
  lAgent.RealName := 'Natasha Romanoff';
  lAgent.PrimarySkill.Name := 'Espionage';
  lAgent.PrimarySkill.Level := 10;
  Result.Add(lAgent);

  lAgent := TAgent.Create;
  lAgent.CodeName := 'Hawkeye';
  lAgent.RealName := 'Clint Barton';
  lAgent.PrimarySkill.Name := 'Marksmanship';
  lAgent.PrimarySkill.Level := 10;
  Result.Add(lAgent);
end;

function TRendersController.GetAgentsAsCSV(
  const Preset: String): String;
var
  lMem: TFDMemTable;
  lSettings: TMVCCSVExportSettings;
begin
  if SameText(Preset, 'excel') then
    lSettings := TMVCCSVExportSettings.Excel
  else if SameText(Preset, 'rfc4180') then
    lSettings := TMVCCSVExportSettings.RFC4180
  else
    lSettings := TMVCCSVExportSettings.Default;

  lMem := TFDMemTable.Create(nil);
  try
    lMem.FieldDefs.Add('code_name', ftString, 30);
    lMem.FieldDefs.Add('real_name', ftString, 40);
    lMem.FieldDefs.Add('clearance', ftInteger);
    lMem.FieldDefs.Add('hourly_rate', ftCurrency);
    lMem.CreateDataSet;

    lMem.AppendRecord(['Black Widow', 'Natasha Romanoff', 10, 1250.50]);
    lMem.AppendRecord(['Hawkeye', 'Clint Barton', 9, 980.75]);
    lMem.AppendRecord(['Falcon', 'Sam Wilson', 8, 875.00]);

    Result := lMem.AsCSV(lSettings);
  finally
    lMem.Free;
  end;
end;

function TRendersController.GetSkillNames: TMVCListOfString;
begin
  Result := TMVCListOfString.Create;
  Result.Add('Espionage');
  Result.Add('Marksmanship');
  Result.Add('Hand-to-hand');
  Result.Add('Piloting');
end;

function TRendersController.GetClearanceLevels: TMVCListOfInteger;
begin
  Result := TMVCListOfInteger.Create;
  Result.Add(1);
  Result.Add(3);
  Result.Add(5);
  Result.Add(8);
  Result.Add(10);
end;

function TRendersController.GetHero(const id: Integer): THero;
begin
  Result := THero.Create;
  Result.Name := 'Steve Rogers';
  // CallSign left unset (NullableString with no value)
  // Sidekick left nil
end;

function TRendersController.GetGadget(const id: Integer): TGadget;
begin
  Result := TGadget.Create;
  Result.Id := StringToGUID('{550E8400-E29B-41D4-A716-446655440000}');
  Result.LegacyId := StringToGUID('{550E8400-E29B-41D4-A716-446655440000}');
  Result.Name := 'Repulsor Mk II';
end;

function TRendersController.GetMission(const id: Integer): TMission;
begin
  Result := TMission.Create;
  Result.Name := 'Operation Insight';
  // ActivatedOn left at 0 -> serializes as the 1899-12-30 epoch
  // RetiredOn left unset -> serializes as null
  Result.PrecisionFactor := 1E-10;
end;

function TRendersController.GetAgentsStreamed: TMVCStreamedResponse;
var
  lMem: TFDMemTable;
  I: Integer;
begin
  // A row source that stands in for a large, forward-only query. The
  // point of this endpoint is not the source but the render: the
  // framework flushes the JSON array to the socket as chunked transfer,
  // so the full payload is never assembled in memory and framework-side
  // RAM stays flat regardless of row count. StreamDataSet owns and frees
  // the dataset after rendering (AOwnsDataSet = True), so I do not.
  lMem := TFDMemTable.Create(nil);
  lMem.FieldDefs.Add('id', ftInteger);
  lMem.FieldDefs.Add('code_name', ftString, 40);
  lMem.FieldDefs.Add('clearance', ftInteger);
  lMem.CreateDataSet;
  for I := 1 to 100000 do
    lMem.AppendRecord([I, 'Agent ' + I.ToString, 1 + (I mod 10)]);
  lMem.First;
  Result := StreamDataSet(lMem, ncLowerCase, True);
end;

procedure TRendersController.StreamAgentsAsJSONArray;
var
  lWriter: TMVCJSONArrayWriter;
  lAgent: TAgent;
  I: Integer;
begin
  // The explicit-writer variant. This is the one sanctioned place where
  // an action is a procedure rather than a function: the writer takes
  // over the socket, so there is nothing to return. Each agent is built,
  // serialized, sent and freed inside the loop, so exactly one agent and
  // one JSON value live at any instant: genuinely flat RAM end to end.
  lWriter := TMVCJSONArrayWriter.Create(Context);
  try
    for I := 1 to 100000 do
    begin
      if not lWriter.Connected then // client went away: stop early
        Break;
      lAgent := TAgent.Create;
      try
        lAgent.CodeName := 'Agent ' + I.ToString;
        lAgent.RealName := 'Operative ' + I.ToString;
        lAgent.PrimarySkill.Name := 'Field';
        lAgent.PrimarySkill.Level := 1 + (I mod 10);
        lWriter.Send(Serializer.SerializeObject(lAgent));
      finally
        lAgent.Free;
      end;
    end;
  finally
    lWriter.Free; // emits the closing "]" and closes the socket
  end;
end;

end.
