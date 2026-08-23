unit EntitiesU;

interface

type
  TProduct = class
  private
    FID: Integer;
    FName: String;
    FPrice: Currency;
    FCategory: String;
  public
    property ID: Integer read FID write FID;
    property Name: String read FName write FName;
    property Price: Currency read FPrice write FPrice;
    property Category: String read FCategory write FCategory;
  end;

implementation

{ TProduct }


end.
