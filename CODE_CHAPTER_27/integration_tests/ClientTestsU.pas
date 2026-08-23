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
// Integration tests: the fixture starts the sample server in-process via
// the Indy-direct IMVCServer (Listen in Setup, Stop in TearDown) and drives
// it with TMVCRESTClient. The server is bound to port 8135 so it never
// clashes with the demo server on 8125.
//
// ***************************************************************************

unit ClientTestsU;

interface

uses
  DUnitX.TestFramework,
  MVCFramework,
  MVCFramework.Server.Intf,
  MVCFramework.RESTClient.Intf;

const
  TEST_PORT = 8135;

type
  [TestFixture]
  TClientIntegrationTests = class
  private
    FEngine: TMVCEngine;
    FServer: IMVCServer;
    function NewClient: IMVCRESTClient;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure Test_Get_People_Returns_200_And_Three_Items;
    [Test]
    procedure Test_Get_Person_Returns_Expected_Payload;
    [Test]
    procedure Test_Post_Person_Returns_201_With_Location;
    [Test]
    procedure Test_Put_Person_Echoes_Body;
    [Test]
    procedure Test_Patch_Person_Returns_204;
    [Test]
    procedure Test_Delete_Person_Returns_204;
    [Test]
    procedure Test_Secret_Without_Token_Is_401;
    [Test]
    procedure Test_Secret_With_Bearer_Token_Is_200;
    [Test]
    procedure Test_Upload_File_Is_Summarized;
    [Test]
    procedure Test_Download_File_Has_Expected_Content;
  end;

implementation

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  MVCFramework.Commons,
  MVCFramework.Server.Factory,
  MVCFramework.RESTClient,
  SampleEngineConfigU;

{ TClientIntegrationTests }

procedure TClientIntegrationTests.Setup;
begin
  FEngine := TMVCEngine.Create(
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.DefaultContentType] :=
        TMVCConstants.DEFAULT_CONTENT_TYPE;
      Config[TMVCConfigKey.LoadSystemControllers] := 'false';
      Config[TMVCConfigKey.ExposeServerSignature] := 'false';
    end);
  ConfigureSampleEngine(FEngine);
  FServer := TMVCServerFactory.CreateIndyDirect(FEngine);
  // Listen is non-blocking: it returns once the socket is open, so the
  // fixture can keep running. RunAndWait would block the test thread.
  FServer.Listen(TEST_PORT);
end;

procedure TClientIntegrationTests.TearDown;
begin
  if Assigned(FServer) then
  begin
    FServer.Stop;
    FServer := nil;
  end;
  FreeAndNil(FEngine);
end;

function TClientIntegrationTests.NewClient: IMVCRESTClient;
begin
  Result := TMVCRESTClient.New.BaseURL('localhost', TEST_PORT);
end;

procedure TClientIntegrationTests.Test_Get_People_Returns_200_And_Three_Items;
var
  LResp: IMVCRESTResponse;
begin
  LResp := NewClient.Get('/api/people');
  Assert.AreEqual(200, LResp.StatusCode);
  Assert.AreEqual(3, LResp.ToJSONArray.Count);
end;

procedure TClientIntegrationTests.Test_Get_Person_Returns_Expected_Payload;
var
  LResp: IMVCRESTResponse;
begin
  LResp := NewClient.Get('/api/people/1');
  Assert.AreEqual(200, LResp.StatusCode);
  Assert.AreEqual('Daniele', LResp.ToJSONObject.S['firstName']);
  Assert.AreEqual('Teti', LResp.ToJSONObject.S['lastName']);
end;

procedure TClientIntegrationTests.Test_Post_Person_Returns_201_With_Location;
var
  LResp: IMVCRESTResponse;
begin
  LResp := NewClient.Post('/api/people',
    '{"firstName":"Scott","lastName":"Lang"}');
  Assert.AreEqual(201, LResp.StatusCode);
  Assert.AreEqual('/api/people/99', LResp.HeaderValue('Location'));
end;

procedure TClientIntegrationTests.Test_Put_Person_Echoes_Body;
var
  LResp: IMVCRESTResponse;
begin
  LResp := NewClient.Put('/api/people/7',
    '{"firstName":"Steve","lastName":"Rogers"}');
  Assert.AreEqual(200, LResp.StatusCode);
  // OKResponse(TObject) wraps the body under a "data" node.
  Assert.AreEqual('Steve',
    LResp.ToJSONObject.O['data'].S['firstName']);
end;

procedure TClientIntegrationTests.Test_Patch_Person_Returns_204;
var
  LResp: IMVCRESTResponse;
begin
  LResp := NewClient.Patch('/api/people/7', '{}');
  Assert.AreEqual(204, LResp.StatusCode);
end;

procedure TClientIntegrationTests.Test_Delete_Person_Returns_204;
var
  LResp: IMVCRESTResponse;
begin
  LResp := NewClient.Delete('/api/people/7');
  Assert.AreEqual(204, LResp.StatusCode);
end;

procedure TClientIntegrationTests.Test_Secret_Without_Token_Is_401;
var
  LResp: IMVCRESTResponse;
begin
  LResp := NewClient.Get('/api/secret');
  Assert.AreEqual(401, LResp.StatusCode);
end;

procedure TClientIntegrationTests.Test_Secret_With_Bearer_Token_Is_200;
var
  LClient: IMVCRESTClient;
  LToken: string;
  LResp: IMVCRESTResponse;
begin
  LClient := NewClient;
  LToken := LClient
    .SetBasicAuthorization('tony', 'tony')
    .Post('/login', '{}')
    .ToJSONObject.S['token'];
  Assert.IsFalse(LToken.IsEmpty, 'login must return a token');

  LResp := LClient.SetBearerAuthorization(LToken).Get('/api/secret');
  Assert.AreEqual(200, LResp.StatusCode);
  Assert.AreEqual('Natasha',
    LResp.ToJSONObject.O['data'].S['firstName']);
end;

procedure TClientIntegrationTests.Test_Upload_File_Is_Summarized;
var
  LFile: string;
  LResp: IMVCRESTResponse;
begin
  LFile := TPath.Combine(TPath.GetTempPath, 'ch26_test_upload.txt');
  TFile.WriteAllText(LFile, 'twelve bytes');
  try
    LResp := NewClient
      .AddFile('file', LFile, 'text/plain')
      .Post('/api/upload');
    Assert.AreEqual(200, LResp.StatusCode);
    Assert.AreEqual('ch26_test_upload.txt',
      LResp.ToJSONObject.O['data'].S['fileName']);
  finally
    TFile.Delete(LFile);
  end;
end;

procedure TClientIntegrationTests.Test_Download_File_Has_Expected_Content;
var
  LResp: IMVCRESTResponse;
begin
  LResp := NewClient.Get('/api/files/report.txt');
  Assert.AreEqual(200, LResp.StatusCode);
  Assert.StartsWith('text/plain', LResp.ContentType);
  Assert.Contains(LResp.Content, '3.5.0-silicon-rc4');
end;

initialization

TDUnitX.RegisterTestFixture(TClientIntegrationTests);

end.
