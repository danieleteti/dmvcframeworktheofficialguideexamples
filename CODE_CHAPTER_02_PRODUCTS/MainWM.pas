unit MainWM;

interface

uses
  System.SysUtils,
  System.Classes,
  Web.HTTPApp,
  MVCFramework;

type
  TProductsWebModule = class(TWebModule)
    procedure WebModuleCreate(Sender: TObject);
    procedure WebModuleDestroy(Sender: TObject);
  private
    FMVCEngine: TMVCEngine;
  end;

var
  WebModuleClass: TComponentClass = TProductsWebModule;

implementation

{$R *.dfm}

uses
  Controller.ProductsU,
  MVCFramework.Commons;

procedure TProductsWebModule.WebModuleCreate(Sender: TObject);
begin
  FMVCEngine := TMVCEngine.Create(Self,
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.PathPrefix] := '';
      Config[TMVCConfigKey.LoadSystemControllers] := 'true';
    end);

  FMVCEngine.AddController(TProductsController);
end;

procedure TProductsWebModule.WebModuleDestroy(Sender: TObject);
begin
  FMVCEngine.Free;
end;

end.
