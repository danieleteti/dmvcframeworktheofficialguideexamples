unit RecordsU;

interface

uses
  MVCFramework.Serializer.Commons;

type
  [MVCNameCase(ncLowerCase)]
  TServerInfo = record
    Version: String;
    Uptime: Integer;
    ActiveConnections: Integer;
    ServerName: String;
  end;

  [MVCNameCase(ncLowerCase)]
  TAPIStatus = record
    Status: String;
    Message: String;
    Timestamp: TDateTime;
    RequestID: String;
  end;

  [MVCNameCase(ncLowerCase)]
  TCustomerSummary = record
    ID: Integer;
    Name: String;
    OrderCount: Integer;
    TotalSpent: Currency;
  end;

  [MVCNameCase(ncLowerCase)]
  TProductCategory = record
    ID: Integer;
    Name: String;
    ProductCount: Integer;
    Description: String;
  end;

implementation

end.
