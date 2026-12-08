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
    [MVCPath('/agents/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetAgent(const id: Integer): TAgent;

    [MVCPath('/agents')]
    [MVCHTTPMethod([httpGET])]
    function GetAgents: TObjectList<TAgent>;

    [MVCPath('/agents.csv')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_CSV)]
    function GetAgentsAsCSV(
      const [MVCFromQueryString('preset', 'default')] Preset: String): String;

    [MVCPath('/skill-names')]
    [MVCHTTPMethod([httpGET])]
    function GetSkillNames: TMVCListOfString;

    [MVCPath('/clearance-levels')]
    [MVCHTTPMethod([httpGET])]
    function GetClearanceLevels: TMVCListOfInteger;

    [MVCPath('/heroes/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetHero(const id: Integer): THero;

    [MVCPath('/gadgets/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetGadget(const id: Integer): TGadget;

    [MVCPath('/missions/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetMission(const id: Integer): TMission;

    [MVCPath('/agents/streamed')]
    [MVCHTTPMethod([httpGET])]
    function GetAgentsStreamed: TMVCStreamedResponse;

    [MVCPath('/agents/jsonarray')]
    [MVCHTTPMethod([httpGET])]
    procedure StreamAgentsAsJSONArray;

    [MVCPath('/agents/items')]
    [MVCHTTPMethod([httpGET])]
    function GetAgentItems(
      const [MVCFromQueryString('count', 100000)] Count: Integer)
      : TMVCStreamedResponse;

    [MVCPath('/agents/each')]
    [MVCHTTPMethod([httpGET])]
    function GetAgentEach(
      const [MVCFromQueryString('count', 100000)] Count: Integer)
      : TMVCStreamedResponse;

    [MVCPath('/agents/range')]
    [MVCHTTPMethod([httpGET])]
    function GetAgentRange(
      const [MVCFromQueryString('count', 100000)] Count: Integer)
      : TMVCStreamedResponse;

    [MVCPath('/telemetry')]
    [MVCHTTPMethod([httpPOST])]
    function PostTelemetry(
      const [MVCFromBody] Telemetry: TTelemetry): TTelemetry;

    [MVCPath('/vnd/agents')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces('application/vnd.api+json')]
    function GetAgentsVnd: TObjectList<TAgent>;

    [MVCPath('/vnd/agents')]
    [MVCHTTPMethod([httpPOST])]
    [MVCConsumes('application/vnd.api+json')]
    [MVCProduces('application/vnd.api+json')]
    function CreateAgentVnd(
      [MVCFromBody] const Agent: TAgent): IMVCResponse;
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
  MVCFramework.DataSet.Utils,
  MVCFramework.Logger,
  AgentRangeU;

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
  Result.PrecisionFactor := 1E-10;
end;

function TRendersController.GetAgentsStreamed: TMVCStreamedResponse;
var
  lMem: TFDMemTable;
  I: Integer;
begin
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
  lWriter := TMVCJSONArrayWriter.Create(Context);
  try
    for I := 1 to 100000 do
    begin
      if not lWriter.Connected then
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
    lWriter.Free;
  end;
end;

function TRendersController.GetAgentItems(
  const Count: Integer): TMVCStreamedResponse;
var
  lNext: Integer;
begin
  lNext := 0;
  Result := StreamItems<TAgent>(
    function(out AItem: TAgent): Boolean
    begin
      Inc(lNext);
      Result := lNext <= Count;
      if Result then
        AItem := NewFieldAgent(lNext);
    end,
    True,
    procedure
    begin
      LogI(Format('agents/items: done after %d agents',
        [lNext - 1]));
    end);
end;

function TRendersController.GetAgentEach(
  const Count: Integer): TMVCStreamedResponse;
begin
  Result := StreamEach<TAgent>(
    procedure(const AYield: TMVCYield<TAgent>)
    var
      I: Integer;
    begin
      for I := 1 to Count do
        if not AYield(NewFieldAgent(I)) then
          Exit;
    end);
end;

function TRendersController.GetAgentRange(
  const Count: Integer): TMVCStreamedResponse;
begin
  Result := StreamItems<TAgent>(TAgentRange.Create(Count));
end;

function TRendersController.PostTelemetry(
  const Telemetry: TTelemetry): TTelemetry;
begin
  Result := Telemetry;
end;

function TRendersController.GetAgentsVnd: TObjectList<TAgent>;
begin
  Result := GetAgents;
end;

function TRendersController.CreateAgentVnd(
  const Agent: TAgent): IMVCResponse;
begin
  Result := CreatedResponse('/api/agents/3', Agent);
end;

end.
