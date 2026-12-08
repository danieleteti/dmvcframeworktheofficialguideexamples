// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program ClientDemo;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.SyncObjs,
  System.Net.URLClient,
  MVCFramework.Commons,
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
  LAB_CERT_SERIAL = '6A2C4F328BA8EF701FD5DF389AB106B7228A5894';
  PUBLIC_HTTPS_HOST = 'https://api.github.com';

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
  try
    Writeln('People returned: ', LArr.Count);
    Writeln('First: ', LArr.O[0].S['firstName'], ' ',
      LArr.O[0].S['lastName']);
  finally
    LArr.Free;
  end;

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
  LJSON: TJDOJsonObject;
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
  LJSON := LResp.ToJSONObject;
  try
    LToken := LJSON.S['token'];
  finally
    LJSON.Free;
  end;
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
  LUpload := TPath.Combine(TPath.GetTempPath, 'ch27_upload.txt');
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
  LDownloaded := TPath.Combine(TPath.GetTempPath, 'ch27_report.txt');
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

procedure DemoQueryAndForm(const AClient: IMVCRESTClient);
var
  LResp: IMVCRESTResponse;
begin
  Section('QUERY /api/people/search');
  LResp := AClient.Query('/api/people/search', '{"lastName":"Banner"}');
  Writeln('Status: ', LResp.StatusCode);
  Writeln('Body: ', LResp.Content);

  Section('POST /api/people/form (urlencoded body)');
  LResp := AClient.Post('/api/people/form',
    'firstName=Wanda&lastName=Maximoff',
    'application/x-www-form-urlencoded');
  Writeln('Status: ', LResp.StatusCode);
  Writeln('Body: ', LResp.Content);
end;

procedure DemoProblem(const AClient: IMVCRESTClient);
var
  LResp: IMVCRESTResponse;
  LProblem: TJDOJsonObject;
begin
  Section('POST /api/people/1/retire (RFC 7807 problem)');
  LResp := AClient.Post('/api/people/1/retire');
  Writeln('Status: ', LResp.StatusCode, ' ', LResp.StatusText);
  Writeln('Content-Type: ', LResp.ContentType);
  if LResp.ContentType.StartsWith('application/problem+json') then
  begin
    LProblem := LResp.ToJSONObject;
    try
      Writeln('Title: ', LProblem.S['title']);
      Writeln('Detail: ', LProblem.S['detail']);
    finally
      LProblem.Free;
    end;
  end;
end;

procedure DemoJSONLines(const AClient: IMVCRESTClient);
var
  LResp: IMVCRESTResponse;
begin
  Section('GET /api/people/stream as JSON Lines');
  LResp := AClient
    .Accept('application/x-ndjson')
    .AddQueryStringParam('count', 3)
    .Get('/api/people/stream');
  Writeln('Content-Type: ', LResp.ContentType);
  Write(LResp.Content);
end;

procedure DemoCertificates;
var
  LResp: IMVCRESTResponse;
  LLabClient: IMVCRESTClient;
begin
  Section('HTTPS with a self-signed certificate, no validation proc');
  try
    LResp := TMVCRESTClient.New
      .BaseURL('https://localhost:8443')
      .Get('/api/ping');
    Writeln('Status: ', LResp.StatusCode);
  except
    on E: Exception do
      Writeln('Refused: ', E.ClassName, ': ', E.Message);
  end;

  Section('HTTPS to a host whose chain Windows trusts, no validation proc');
  LResp := TMVCRESTClient.New
    .BaseURL(PUBLIC_HTTPS_HOST)
    .Get('/');
  Writeln('Status: ', LResp.StatusCode);

  Section('HTTPS with a validation proc that also trusts the lab certificate');
  LLabClient := TMVCRESTClient.New
    .BaseURL('https://localhost:8443')
    .SetValidateServerCertificateProc(
      procedure(const aSender: TObject; const aRequest: TURLRequest;
        const aCertificate: TCertificate; var aAccepted: Boolean)
      begin
        Writeln('Asked about: ', aCertificate.Subject,
          ', serial ', aCertificate.SerialNum);
        Writeln('  platform says ', BoolToStr(aAccepted, True));
        aAccepted := aAccepted or
          (aCertificate.SerialNum = LAB_CERT_SERIAL);
      end);
  LResp := LLabClient.Get('/api/ping');
  Writeln('Status: ', LResp.StatusCode);
  Writeln('Body:');
  Writeln(LResp.Content);

  Section('The same proc on a host the platform already trusts');
  LResp := TMVCRESTClient.New
    .BaseURL(PUBLIC_HTTPS_HOST)
    .SetValidateServerCertificateProc(
      procedure(const aSender: TObject; const aRequest: TURLRequest;
        const aCertificate: TCertificate; var aAccepted: Boolean)
      begin
        Writeln('Asked about: ', aCertificate.Subject);
        Writeln('  platform says ', BoolToStr(aAccepted, True));
        aAccepted := aAccepted or
          (aCertificate.SerialNum = LAB_CERT_SERIAL);
      end)
    .Get('/');
  Writeln('Status: ', LResp.StatusCode);
end;

procedure RunDemo;
var
  LClient: IMVCRESTClient;
procedure DemoAdapter;
var
  lService: IPeopleService;
  lPeople: TObjectList<TPerson>;
  lPerson: TPerson;
begin
  Section('TRESTAdapter: the same API as a Delphi interface');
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
  DemoQueryAndForm(LClient);
  DemoProblem(LClient);
  DemoJSONLines(LClient);
  DemoSSE;
  DemoAdapter;
  Writeln;
  Writeln('Demo completed against DMVCFramework ' + DMVCFRAMEWORK_VERSION + '.');
end;

begin
  IsMultiThread := True;
  try
    if SameText(ParamStr(1), 'tls') then
      DemoCertificates
    else
      RunDemo;
  except
    on E: Exception do
      Writeln('ERROR ', E.ClassName, ': ', E.Message);
  end;
end.
