unit RecordsU;

interface

uses
  MVCFramework.Serializer.Commons;

type
  /// <summary>
  /// Simple record for demonstrating basic record serialization.
  /// Records are value types and need no memory management.
  /// </summary>
  [MVCNameCase(ncLowerCase)]
  TServerInfo = record
    Version: String;
    Uptime: Integer;
    ActiveConnections: Integer;
    ServerName: String;
  end;

  /// <summary>
  /// Record for API status responses.
  /// </summary>
  [MVCNameCase(ncLowerCase)]
  TAPIStatus = record
    Status: String;
    Message: String;
    Timestamp: TDateTime;
    RequestID: String;
  end;

  /// <summary>
  /// Customer summary for demonstrating TArray&lt;Record&gt;.
  /// </summary>
  [MVCNameCase(ncLowerCase)]
  TCustomerSummary = record
    ID: Integer;
    Name: String;
    OrderCount: Integer;
    TotalSpent: Currency;
  end;

  /// <summary>
  /// Product category record for array demonstrations.
  /// </summary>
  [MVCNameCase(ncLowerCase)]
  TProductCategory = record
    ID: Integer;
    Name: String;
    ProductCount: Integer;
    Description: String;
  end;

implementation

end.
