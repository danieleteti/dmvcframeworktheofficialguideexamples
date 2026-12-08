// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit RoutesU;

{$I dmvcframework.inc}

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  MVCFramework.MinimalAPI,
  EntitiesU;

type
  TBookSearch = record
    [MVCFromQueryString('q', '')]
    Query: string;
    [MVCFromQueryString('limit', 50)]
    Limit: Integer;
    [MVCFromHeader('X-Tenant', 'public')]
    Tenant: string;
  end;

  TFormDemo = record
    [MVCFromContentField('name', '')]
    Name: string;
    [MVCFromContentField('tag')]
    Tags: TArray<string>;
  end;

  [MVCNameCase(ncCamelCase)]
  TBookQuery = class
  private
    fTitle: string;
    fFromYear: Integer;
    fToYear: Integer;
  public
    constructor Create;
    property Title: string read fTitle write fTitle;
    property FromYear: Integer read fFromYear write fFromYear;
    property ToYear: Integer read fToYear write fToYear;
  end;

procedure ConfigureGuards(const AEngine: TMVCEngine);
procedure ConfigureRoutes(const ARoot: TMVCRouteGroup<TObject>);

implementation

uses
  System.SysUtils,
  System.DateUtils,
  System.Generics.Collections,
  System.Diagnostics,
  System.NetEncoding,
  JsonDataObjects,
  MVCFramework.Logger,
  MVCFramework.ActiveRecord,
  MVCFramework.JWT,
  MVCFramework.Filters,
  MVCFramework.Filters.ActiveRecord,
  MVCFramework.Filters.Authentication,
  ConnectionU,
  AuthU,
  ServicesU;

const
  JWT_SECRET = 'change-this-secret-in-production-use-a-strong-key';
  LOGIN_SEGMENT = '/api/v1/login';

  METRICS_PATH = '/metrics';
  OPS_PATH = '/ops';
  METRICS_TOKEN = 'scraper-7f3c9a1e5b8d2046';

constructor TBookQuery.Create;
begin
  inherited Create;
  fFromYear := 0;
  fToYear := 9999;
end;

function JWTBearerValidator(const ASecret: string): TMVCBearerValidator;
begin
  Result := function (const AToken: string; out AUserName: string;
                      var ARoles: TArray<string>): Boolean
    var
      lJWT: TJWT;
      lError: string;
    begin
      AUserName := '';
      lJWT := TJWT.Create(ASecret, 0);
      try
        lJWT.HMACAlgorithm := 'HS512';
        lJWT.RegClaimsToChecks := [TJWTCheckableClaim.ExpirationTime,
          TJWTCheckableClaim.IssuedAt];
        Result := lJWT.LoadToken(AToken, lError);
        if Result then
        begin
          AUserName := lJWT.CustomClaims['username'];
          ARoles := lJWT.CustomClaims['roles'].Split([',']);
        end;
      finally
        lJWT.Free;
      end;
    end;
end;

procedure ConfigureGuards(const AEngine: TMVCEngine);
begin
  AEngine
    .Use(AllowedHostHTTPFilter([], METRICS_PATH))
    .Use(BearerAuthHTTPFilter(StaticBearerTokens(
      [TPair<string, string>.Create('scraper', METRICS_TOKEN)]), METRICS_PATH))
    .Use(AllowedMethodsHTTPFilter([httpGET], METRICS_PATH))
    .Use(AllowedOriginHTTPFilter([], OPS_PATH))
    .Use(BearerAuthHTTPFilter(JWTBearerValidator(JWT_SECRET), OPS_PATH));
end;

function BuildClaims: TJWTClaimsSetup;
begin
  Result := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := 'Ch29MinimalAPI';
      JWT.Claims.IssuedAt := Now;
      JWT.Claims.ExpirationTime := Now + OneHour;
    end;
end;

function LoggingEndpointFilter: TMVCEndpointFilter;
begin
  Result := function (const Ctx: TWebContext;
                       const Next: TMVCEndpointFilterNext): IMVCResponse
    var
      lSW: TStopwatch;
    begin
      lSW := TStopwatch.StartNew;
      LogI(Format('--> %s %s', [Ctx.Request.HTTPMethodAsString,
        Ctx.Request.PathInfo]));
      try
        Result := Next();
        if Result <> nil then
          LogI(Format('<-- %d %s', [Result.StatusCode, Ctx.Request.PathInfo]));
      finally
        LogI(Format('    elapsed=%dms', [lSW.ElapsedMilliseconds]));
      end;
    end;
end;

procedure ConfigureRoutes(const ARoot: TMVCRouteGroup<TObject>);
var
  lApi: TMVCRouteGroup<TApiInfo>;
  lAdmin: TMVCRouteGroup<TApiInfo>;
  lWeb: TMVCRouteGroup<TObject>;
  lOps: TMVCRouteGroup<TObject>;
begin
  ARoot.MapGet('/health',
    function: IMVCResponse
    begin
      Result := Ok('OK');
    end)
    .WithName('health')
    .WithSummary('Liveness probe')
    .WithTags('ops');

  ARoot.MapMethods([httpGET, httpHEAD], '/ping',
    function: IMVCResponse
    begin
      Result := Ok('pong');
    end)
    .WithName('ping')
    .WithTags('ops');

  ARoot.MapGet('/internal/buildinfo',
    function: IMVCResponse
    begin
      Result := Ok('Municipal Library Minimal API');
    end)
    .WithName('buildinfo')
    .WithTags('ops')
    .WithOpenAPI(oavHidden);

  ARoot.MapPost<TMVCFormFile>('/upload',
    function (F: TMVCFormFile): IMVCResponse
    var
      lJson: TJsonObject;
    begin
      if F = nil then
        Exit(BadRequest('no file in the multipart body'));
      lJson := TJsonObject.Create;
      lJson.S['fileName'] := F.FileName;
      lJson.S['contentType'] := F.ContentType;
      lJson.L['size'] := F.Size;
      Result := Ok(lJson);
    end);

  ARoot.MapPost<TFormDemo>('/echo-form',
    function (Form: TFormDemo): IMVCResponse
    var
      lJson: TJsonObject;
      lTags: TJsonArray;
      lTag: string;
    begin
      lJson := TJsonObject.Create;
      lJson.S['name'] := Form.Name;
      lTags := lJson.A['tags'];
      for lTag in Form.Tags do
        lTags.Add(lTag);
      Result := Ok(lJson);
    end)
    .WithName('echo_form')
    .WithSummary('Form-field and repeated-key binding')
    .WithTags('demo');

  lApi := ARoot
    .Prefix<TApiInfo>('/api/v1',
      TApiInfo.Create('Municipal Library Minimal API', '1.0'))
    .Use(LoggingEndpointFilter())
    .Use(CORSEndpointFilter())
    .Use(JWTAuthenticationBundle(TAppAuthentication.Create, BuildClaims(),
      JWT_SECRET, LOGIN_SEGMENT))
    .Use(ActiveRecordEndpointFilter(CON_DEF_NAME));

  lApi.MapGet<TApiInfo>('/info',
    function (Info: TApiInfo): IMVCResponse
    begin
      Result := Ok(Info, False);
    end)
    .WithName('api_info')
    .WithSummary('API name and version')
    .WithTags('ops')
    .Produces<TApiInfo>;

  lApi.MapGet<IStatsService>('/stats',
    function (Svc: IStatsService): IMVCResponse
    var
      lJson: TJsonObject;
    begin
      lJson := TJsonObject.Create;
      lJson.I['totalBooks'] := Svc.TotalBooks;
      Result := Ok(lJson);
    end)
    .WithName('stats')
    .WithSummary('Catalog statistics')
    .WithTags('ops');

  lApi.MapGet<TBookSearch>('/books',
    function (Search: TBookSearch): IMVCResponse
    begin
      LogI('Listing books for tenant ' + Search.Tenant);
      if Search.Query.IsEmpty then
        Result := Ok(TMVCActiveRecord.SelectRQL<TBook>('sort(+title)',
          Search.Limit))
      else
        Result := Ok(TMVCActiveRecord.SelectRQL<TBook>(
          Format('contains(title,"%s")', [Search.Query]), Search.Limit));
    end)
    .WithName('list_books')
    .WithSummary('List or search books')
    .WithTags('books');

  lApi.MapMethods<TBookQuery>([httpQUERY, httpPOST], '/books/search',
    function (Criteria: TBookQuery): IMVCResponse
    begin
      Result := Ok(TMVCActiveRecord.Where<TBook>(
        'title ILIKE ? AND pub_year BETWEEN ? AND ? ORDER BY title',
        ['%' + Criteria.Title + '%', Criteria.FromYear, Criteria.ToYear]));
    end)
    .WithName('search_books')
    .WithSummary('Search books by title and publication years')
    .WithTags('books');

  lApi.MapGet<Integer>('/books/($id:int)',
    function (ID: Integer): IMVCResponse
    var
      lBook: TBookAndAuthor;
    begin
      lBook := TMVCActiveRecord.SelectOne<TBookAndAuthor>(
        'SELECT b.*, a.full_name FROM books b ' +
        'JOIN authors a ON b.author_id = a.id WHERE b.id = ?', [ID], False);
      if lBook = nil then
        Result := NotFound(Format('Book %d not found', [ID]))
      else
        Result := Ok(lBook);
    end)
    .WithName('get_book')
    .WithSummary('Read one book with its author')
    .WithTags('books')
    .Produces<TBookAndAuthor>;

  lApi.MapPost<TBook>('/books',
    function (Book: TBook): IMVCResponse
    begin
      Book.Insert;
      LogI('Created book ' + Book.ID.ToString);
      Result := Created(Format('/api/v1/books/%d', [Book.ID]), Book);
    end)
    .WithName('create_book')
    .WithSummary('Create a book')
    .WithTags('books');

  lApi.MapPut<Integer, TBook>('/books/($id:int)',
    function (ID: Integer; Book: TBook): IMVCResponse
    begin
      Book.ID := ID;
      Book.Update;
      Result := NoContent;
    end)
    .WithName('update_book')
    .WithSummary('Replace a book')
    .WithTags('books');

  lAdmin := lApi
    .Prefix('/admin')
    .Use(RequireRoleEndpointFilter('admin'));

  lAdmin.MapDelete<Integer>('/books/($id:int)',
    function (ID: Integer): IMVCResponse
    var
      lBook: TBook;
    begin
      lBook := TMVCActiveRecord.GetByPK<TBook>(ID, False);
      if lBook = nil then
        Exit(NotFound(Format('Book %d not found', [ID])));
      try
        lBook.Delete;
      finally
        lBook.Free;
      end;
      Result := NoContent;
    end)
    .WithName('delete_book')
    .WithSummary('Delete a book (admin only)')
    .WithTags(['books', 'admin']);

  lWeb := ARoot.AsWeb.Use(ActiveRecordEndpointFilter(CON_DEF_NAME));

  lWeb.MapGet('/',
    function: IMVCResponse
    var
      lBooks: TObjectList<TBook>;
    begin
      lBooks := TMVCActiveRecord.SelectRQL<TBook>('sort(+title)', 50);
      try
        ViewData['books'] := lBooks;
        Result := RenderView('books');
      finally
        lBooks.Free;
      end;
    end);

  lWeb.MapGet<Integer>('/fragments/book-title/($id:int)',
    function (ID: Integer): IMVCResponse
    var
      lBook: TBook;
    begin
      lBook := TMVCActiveRecord.GetByPK<TBook>(ID, False);
      if lBook = nil then
        Exit(NotFound(Format('Book %d not found', [ID])));
      try
        Result := Html('<span class="book-title">' +
          TNetEncoding.HTML.Encode(lBook.Title) + '</span>');
      finally
        lBook.Free;
      end;
    end);

  ARoot.MapGet<IStatsService>(METRICS_PATH,
    function (Svc: IStatsService): IMVCResponse
    var
      lJson: TJsonObject;
    begin
      lJson := TJsonObject.Create;
      lJson.I['totalBooks'] := Svc.TotalBooks;
      Result := Ok(lJson);
    end)
    .Use(ActiveRecordEndpointFilter(CON_DEF_NAME))
    .WithName('metrics')
    .WithTags('ops');

  lOps := ARoot.Prefix(OPS_PATH).Use(RequireRoleEndpointFilter('admin'));
  lOps.MapGet<TWebContext>('/whoami',
    function (Ctx: TWebContext): IMVCResponse
    var
      lJson: TJsonObject;
      lRole: string;
    begin
      lJson := TJsonObject.Create;
      lJson.S['user'] := Ctx.LoggedUser.UserName;
      for lRole in Ctx.LoggedUser.Roles do
        lJson.A['roles'].Add(lRole);
      Result := Ok(lJson);
    end)
    .WithName('whoami')
    .WithTags('ops');
end;

end.
