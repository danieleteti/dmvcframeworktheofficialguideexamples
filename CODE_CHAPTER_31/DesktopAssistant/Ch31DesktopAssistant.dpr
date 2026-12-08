// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program Ch31DesktopAssistant;

uses
  Vcl.Forms,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  BootConfigU in '..\BootConfigU.pas',
  ConnectionU in '..\ConnectionU.pas',
  LibraryServiceU in '..\LibraryServiceU.pas',
  StaffAuthU in '..\StaffAuthU.pas',
  AgentConfigU in '..\AgentConfigU.pas',
  Tools.LibraryU in '..\Tools.LibraryU.pas',
  MainFormU in 'MainFormU.pas';

{$R *.res}

var
  MainForm: TMainForm;

begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  Boot('Ch31DesktopAssistant', False);
  CreatePostgresConnectionDef;
  TLibraryService.EnsureSchema;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
