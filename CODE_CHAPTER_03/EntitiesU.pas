unit EntitiesU;

interface

uses
  MVCFramework.Serializer.Commons;

type
  /// <summary>
  /// Customer entity class demonstrating object serialization
  /// with Functional Actions. MVCNameCase controls JSON naming.
  /// </summary>
  [MVCNameCase(ncLowerCase)]
  TCustomer = class
  private
    FID: Integer;
    FName: String;
    FEmail: String;
    FCity: String;
    FActive: Boolean;
  public
    constructor Create; overload;
    constructor Create(const AID: Integer;
      const AName, AEmail, ACity: String); overload;
    property ID: Integer read FID write FID;
    property Name: String read FName write FName;
    property Email: String read FEmail write FEmail;
    property City: String read FCity write FCity;
    property Active: Boolean read FActive write FActive;
  end;

  /// <summary>
  /// Product entity class for demonstrating TObjectList&lt;T&gt;.
  /// </summary>
  [MVCNameCase(ncLowerCase)]
  TProduct = class
  private
    FID: Integer;
    FName: String;
    FDescription: String;
    FPrice: Currency;
    FInStock: Boolean;
  public
    property ID: Integer read FID write FID;
    property Name: String read FName write FName;
    property Description: String read FDescription
      write FDescription;
    property Price: Currency read FPrice write FPrice;
    property InStock: Boolean read FInStock write FInStock;
  end;

implementation

{ TCustomer }

constructor TCustomer.Create;
begin
  inherited Create;
  FActive := True;
end;

constructor TCustomer.Create(const AID: Integer;
  const AName, AEmail, ACity: String);
begin
  Create;
  FID := AID;
  FName := AName;
  FEmail := AEmail;
  FCity := ACity;
end;

end.
