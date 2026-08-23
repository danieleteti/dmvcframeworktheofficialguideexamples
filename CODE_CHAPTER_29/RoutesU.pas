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

// The whole HTTP surface of the application, expressed as lambda routes.
// There is no controller class here: ConfigureRoutes receives the engine's
// root route group and hangs every endpoint off it.

{$I dmvcframework.inc}

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.MinimalAPI,
  EntitiesU;

type
  // A record bound by hybrid binding: each field declares where it comes
  // from. Missing values fall back to the declared default.
  TBookSearch = record
    [MVCFromQueryString('q', '')]
    Query: string;
    [MVCFromQueryString('limit', 50)]
    Limit: Integer;
    // A record field can come from any source, not just the query string.
    [MVCFromHeader('X-Tenant', 'public')]
    Tenant: string;
  end;

  // A record bound from FORM content fields (application/x-www-form-urlencoded
  // or multipart). A TArray<string> field collects every repeated occurrence
  // of the same field name, so ?tag=a&tag=b arrives as ['a','b'].
  TFormDemo = record
    [MVCFromContentField('name', '')]
    Name: string;
    [MVCFromContentField('tag')]
    Tags: TArray<string>;
  end;

procedure ConfigureRoutes(const ARoot: TMVCRouteGroup<TObject>);

implementation

uses
  System.SysUtils,
  System.DateUtils,
  System.Generics.Collections,
  System.Diagnostics,
  JsonDataObjects,
  MVCFramework.Logger,
  MVCFramework.ActiveRecord,
  MVCFramework.JWT,
  MVCFramework.Filters,
  ConnectionU,
  AuthU,
  ServicesU;

const
  // In a real deployment this comes from dotEnv or a secret manager, never
  // a source literal. See Chapter 12.
  JWT_SECRET = 'change-this-secret-in-production-use-a-strong-key';
  LOGIN_SEGMENT = '/api/v1/login';

// The standard claims every minted token carries.
function BuildClaims: TJWTClaimsSetup;
begin
  Result := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := 'Ch29MinimalAPI';
      JWT.Claims.IssuedAt := Now;
      JWT.Claims.ExpirationTime := Now + OneHour;
    end;
end;

// One filter that logs the request line, the final status and the elapsed
// time around the entire chain. Built once, attached with .Use.
function RequestLoggingFilter: TMVCEndpointFilter;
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

// A role gate that reads the 'roles' claim from the bearer token. In 3.5.0
// the built-in JWT filter validates the token and exposes the user, but it
// does not copy the roles claim into Context.LoggedUser the way BasicAuth
// does, so the stock RequireRole cannot see them. Reading the claim here
// keeps the example honest and shows that a filter is just a function.
function RequireRoleClaim(const ARole: string): TMVCEndpointFilter;
begin
  Result := function (const Ctx: TWebContext;
                       const Next: TMVCEndpointFilterNext): IMVCResponse
    var
      lAuth, lToken, lError, lRole: string;
      lJWT: TJWT;
      lRoles: TArray<string>;
    begin
      lAuth := Ctx.Request.Headers['Authorization'];
      lToken := Copy(lAuth, Length('bearer ') + 1, MaxInt).Trim;
      lJWT := TJWT.Create(JWT_SECRET, 0);
      try
        lJWT.HMACAlgorithm := 'HS512';
        // The outer JWT filter already validated expiry; here we only need
        // the signature to be sound so we can trust the roles claim.
        lJWT.RegClaimsToChecks := [];
        if not lJWT.LoadToken(lToken, lError) then
          Exit(Status(401, 'Invalid token'));
        lRoles := lJWT.CustomClaims.Items['roles'].Split([',']);
      finally
        lJWT.Free;
      end;
      for lRole in lRoles do
        if SameText(lRole, ARole) then
          Exit(Next());
      Result := Status(403, Format('Role "%s" required', [ARole]));
    end;
end;

procedure ConfigureRoutes(const ARoot: TMVCRouteGroup<TObject>);
var
  lApi: TMVCRouteGroup<TApiInfo>;
  lAdmin: TMVCRouteGroup<TApiInfo>;
  lWeb: TMVCRouteGroup<TObject>;
begin
  // -----------------------------------------------------------------------
  // Public liveness probe. No prefix, no filters, no database.
  // -----------------------------------------------------------------------
  ARoot.MapGet('/health',
    function: IMVCResponse
    begin
      Result := Ok('OK');
    end)
    .WithName('health')
    .WithSummary('Liveness probe')
    .WithTags('ops');

  // The same handler answers more than one verb with MapMethods. A monitor
  // that issues HEAD requests and a browser that issues GET both reach this.
  ARoot.MapMethods([httpGET, httpHEAD], '/ping',
    function: IMVCResponse
    begin
      Result := Ok('pong');
    end)
    .WithName('ping')
    .WithTags('ops');

  // GET /internal/buildinfo — an operational detail you do not want advertised
  // in the public contract. WithOpenAPI(False) keeps this single route out of
  // the generated spec: it still answers requests, it just never appears in
  // /openapi.json.
  ARoot.MapGet('/internal/buildinfo',
    function: IMVCResponse
    begin
      Result := Ok('Municipal Library Minimal API');
    end)
    .WithName('buildinfo')
    .WithTags('ops')
    .WithOpenAPI(False);

  // POST /upload — multipart file upload. A TMVCFormFile argument receives the
  // first uploaded file; the stream is request-owned, so the handler never
  // frees it. Try it with:
  //   curl -F 'file=@some.txt' http://localhost:8027/upload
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

  // POST /echo-form — form-field binding. Public (no prefix, no auth) so it is
  // easy to try:
  //   curl -d 'name=Tony&tag=red&tag=blue' http://localhost:8027/echo-form
  // The repeated 'tag' keys collapse into the record's TArray<string> field.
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

  // -----------------------------------------------------------------------
  // /api/v1 — the JSON API. It carries TYPED GROUP DATA (TApiInfo) and a
  // stack of filters that every nested route inherits:
  //   RequestLogging  -> observes everything
  //   CORS            -> cross-origin headers + preflight
  //   ActiveRecord    -> opens/closes the FireDAC connection per request
  //   JWT             -> mints a token on POST /api/v1/login, validates it
  //                      on every other route, fills Context.LoggedUser
  // -----------------------------------------------------------------------
  lApi := ARoot
    .Prefix<TApiInfo>('/api/v1',
      TApiInfo.Create('Municipal Library Minimal API', '1.0'))
    .Use(RequestLoggingFilter())
    .Use(CORS())
    .Use(JWT(TAppAuthentication.Create, BuildClaims(), JWT_SECRET,
      LOGIN_SEGMENT, [TJWTCheckableClaim.ExpirationTime]))
    .Use(ActiveRecord(CON_DEF_NAME));

  // POST /api/v1/login — the JWT filter above intercepts this path, verifies
  // the jwtusername/jwtpassword headers through TAppAuthentication and returns
  // a freshly minted token in the Authorization response header. The route
  // only needs to exist so the filter chain runs for the login path; this
  // handler is never reached.
  lApi.MapPost('/login',
    function: IMVCResponse
    begin
      Result := Status(401);
    end)
    .WithName('login')
    .WithSummary('Exchange credentials for a JWT')
    .WithTags('auth');

  // GET /api/v1/info — reads the typed group data. Owns=False because the
  // group owns the instance and frees it at shutdown.
  lApi.MapGet<TApiInfo>('/info',
    function (Info: TApiInfo): IMVCResponse
    begin
      Result := Ok(Info, False);
    end)
    .WithName('api_info')
    .WithSummary('API name and version')
    .WithTags('ops')
    .Produces<TApiInfo>;

  // GET /api/v1/stats — the IStatsService interface argument is resolved from
  // the DI container. Interfaces are services; classes are data.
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

  // GET /api/v1/books — record hybrid binding (q + limit from the query
  // string). Returns the list straight from ActiveRecord; the framework
  // serializes it and frees it.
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

  // GET /api/v1/books/42 — the :int constraint means only an integer
  // matches; anything else falls through to a 404.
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

  // POST /api/v1/books — the body binds to a TBook. Because TBook carries
  // validators, the framework validates it BEFORE the handler runs and
  // returns a 422 ProblemDetails on failure. We only reach here when valid.
  lApi.MapPost<TBook>('/books',
    function (Book: TBook): IMVCResponse
    begin
      Book.Insert;
      LogI('Created book ' + Book.ID.ToString);
      Result := Created(Format('/api/v1/books/%d', [Book.ID]), 'Book created');
    end)
    .WithName('create_book')
    .WithSummary('Create a book')
    .WithTags('books');

  // PUT /api/v1/books/42 — the id always comes from the URL, never the body.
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

  // -----------------------------------------------------------------------
  // /api/v1/admin — nested group. Plain Prefix INHERITS the whole filter
  // stack above (logging + CORS + ActiveRecord + JWT) and adds a role gate
  // on top. A valid token with the 'admin' role is required.
  // -----------------------------------------------------------------------
  lAdmin := lApi
    .Prefix('/admin')
    .Use(RequireRoleClaim('admin'));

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

  // -----------------------------------------------------------------------
  // A server-rendered HTML page from the SAME lambda surface. .AsWeb marks
  // the group rkWeb: the route renders HTML and is hidden from OpenAPI.
  // -----------------------------------------------------------------------
  lWeb := ARoot.AsWeb.Use(ActiveRecord(CON_DEF_NAME));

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
end;

end.
