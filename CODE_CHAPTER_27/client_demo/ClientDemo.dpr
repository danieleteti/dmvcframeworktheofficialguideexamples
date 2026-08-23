// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************
//
// Console demo exercising TMVCRESTClient against the sample server
// (SampleServer.exe, listening on http://localhost:8125).
//
// ***************************************************************************

program ClientDemo;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.SyncObjs,
  MVCFramework.RESTClient,
  MVCFramework.RESTClient.Intf,
  MVCFramework.SSEClient,
  MVCFramework.RESTAdapter,
  System.Generics.Collections,
  SampleEntitiesU in '..\server\SampleEntitiesU.pas',
  PeopleServiceU in 'PeopleServiceU.pas',
  JsonDataObjects;

const
  BASE = 'http://localhost:8125';

procedure Section(const ATitle: string);
begin
  Writeln;
  Writeln('=== ', ATitle, ' ===');
end;

procedure DemoVerbs(const AClient: IMVCRESTClient);
var
  LResp: IMVCRESTResponse;
  LArr: TJDOJsonArray;
begin
  Section('GET /api/people');
  LResp := AClient.Get('/api/people');
  Writeln('Status: ', LResp.StatusCode, ' ', LResp.StatusText);
  LArr := LResp.ToJSONArray;
  Writeln('People returned: ', LArr.Count);
  Writeln('First: ', LArr.O[0].S['firstName'], ' ',
    LArr.O[0].S['lastName']);

  Section('GET /api/people/1');
  LResp := AClient.Get('/api/people/1');
  Writeln('Status: ', LResp.StatusCode);
  Writeln('Body: ', LResp.Content);

  Section('POST /api/people');
  LResp := AClient.Post('/api/people',
    '{"firstName":"Scott","lastName":"Lang"}');
  Writeln('Status: ', LResp.StatusCode, ' ', LResp.StatusText);
  Writeln('Location: ', LResp.HeaderValue('Location'));

  Section('PUT /api/people/7');
  LResp := AClient.Put('/api/people/7',
    '{"firstName":"Steve","lastName":"Rogers"}');
  Writeln('Status: ', LResp.StatusCode);
  Writeln('Body: ', LResp.Content);

  Section('PATCH /api/people/7');
  LResp := AClient.Patch('/api/people/7', '{}');
  Writeln('Status: ', LResp.StatusCode, ' ', LResp.StatusText);

  Section('DELETE /api/people/7');
  LResp := AClient.Delete('/api/people/7');
  Writeln('Status: ', LResp.StatusCode, ' ', LResp.StatusText);
end;

procedure DemoAuth(const AClient: IMVCRESTClient);
var
  LResp: IMVCRESTResponse;
  LToken: string;
begin
  Section('GET /api/secret without a token (expect 401)');
  LResp := AClient.Get('/api/secret');
  Writeln('Status: ', LResp.StatusCode, ' ', LResp.StatusText);

  Section('POST /login with Basic credentials');
  LResp := AClient
    .SetBasicAuthorization('tony', 'tony')
    .Post('/login', '{}');
  Writeln('Status: ', LResp.StatusCode);
  LToken := LResp.ToJSONObject.S['token'];
  Writeln('Token (first 24 chars): ', LToken.Substring(0, 24), '...');

  Section('GET /api/secret with Bearer token');
  LResp := AClient
    .SetBearerAuthorization(LToken)
    .Get('/api/secret');
  Writeln('Status: ', LResp.StatusCode);
  Writeln('Body: ', LResp.Content);
  AClient.ClearAuthorization;
end;

procedure DemoHeaders(const AClient: IMVCRESTClient);
var
  LResp: IMVCRESTResponse;
begin
  Section('GET /api/people/1 with a custom header');
  LResp := AClient
    .AddHeader('X-Trace-Id', 'demo-12345')
    .Accept('application/json')
    .Get('/api/people/1');
  Writeln('Status: ', LResp.StatusCode);
  Writeln('Content-Type: ', LResp.ContentType);
end;

procedure DemoUploadDownload(const AClient: IMVCRESTClient);
var
  LResp: IMVCRESTResponse;
  LUpload: string;
  LDownloaded: string;
begin
  Section('POST /api/upload (multipart file)');
  LUpload := TPath.Combine(TPath.GetTempPath, 'ch26_upload.txt');
  TFile.WriteAllText(LUpload, 'payload uploaded by the client demo');
  try
    LResp := AClient
      .AddFile('file', LUpload, 'text/plain')
      .Post('/api/upload');
    Writeln('Status: ', LResp.StatusCode);
    Writeln('Server summary: ', LResp.Content);
  finally
    TFile.Delete(LUpload);
  end;

  Section('GET /api/files/report.txt (download to disk)');
  LResp := AClient.Get('/api/files/report.txt');
  Writeln('Status: ', LResp.StatusCode);
  Writeln('Content-Type: ', LResp.ContentType);
  LDownloaded := TPath.Combine(TPath.GetTempPath, 'ch26_report.txt');
  LResp.SaveContentToFile(LDownloaded);
  try
    Writeln('Saved ', TFile.GetSize(LDownloaded),
      ' bytes to ', LDownloaded);
  finally
    TFile.Delete(LDownloaded);
  end;
end;

procedure DemoSSE;
var
  LClient: TMVCSSEClient;
  LReceived: Integer;
  LDone: TEvent;
begin
  Section('SSE: subscribe to /api/ticks for a few events');
  LReceived := 0;
  LDone := TEvent.Create(nil, True, False, '');
  LClient := TMVCSSEClient.Create(BASE + '/api/ticks');
  try
    LClient.OnEvent :=
      procedure(const AId, AEvent, AData: string)
      begin
        Inc(LReceived);
        Writeln(Format('  event #%s [%s]: %s', [AId, AEvent, AData]));
        if LReceived >= 3 then
          LDone.SetEvent;
      end;
    LClient.Start;
    LDone.WaitFor(8000);
    LClient.Stop;
    Writeln('Total events received: ', LReceived);
  finally
    LClient.Free;
    LDone.Free;
  end;
end;

procedure RunDemo;
var
  LClient: IMVCRESTClient;
// The typed alternative: one interface, no URLs at the call site.
procedure DemoAdapter;
var
  lService: IPeopleService;
  lPeople: TObjectList<TPerson>;
  lPerson: TPerson;
begin
  Section('TRESTAdapter: the same API as a Delphi interface');
  // TRESTAdapter<T> descends from TVirtualInterface, so it is reference
  // counted and the interface Build returns keeps it alive. Never Free it:
  // that is an invalid pointer operation, not a leak you are avoiding.
  lService := TRESTAdapter<IPeopleService>.Create.Build('localhost', 8125);

  lPeople := lService.GetPeople;
  try
    Writeln('GetPeople -> ', lPeople.Count, ' people');
  finally
    lPeople.Free;
  end;

  lPerson := lService.GetPerson(1);
  try
    Writeln('GetPerson(1) -> ', lPerson.FirstName, ' ', lPerson.LastName);
  finally
    lPerson.Free;
  end;

  // The adapter owns the [Body] object and frees it, so this instance
  // must not be freed here.
  lPerson := TPerson.Create;
  lPerson.FirstName := 'Wanda';
  lPerson.LastName := 'Maximoff';
  Writeln('CreatePerson -> ', lService.CreatePerson(lPerson));
end;

begin
  LClient := TMVCRESTClient.New.BaseURL('localhost', 8125);
  DemoVerbs(LClient);
  DemoHeaders(LClient);
  DemoAuth(LClient);
  DemoUploadDownload(LClient);
  DemoSSE;
  DemoAdapter;
  Writeln;
  Writeln('Demo completed against DMVCFramework 3.5.0-silicon-rc5.');
end;

begin
  IsMultiThread := True;
  try
    RunDemo;
  except
    on E: Exception do
      Writeln('ERROR ', E.ClassName, ': ', E.Message);
  end;
end.
