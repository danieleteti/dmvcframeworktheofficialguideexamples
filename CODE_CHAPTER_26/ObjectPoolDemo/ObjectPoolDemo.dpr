program ObjectPoolDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  System.Diagnostics,
  MVCFramework.ObjectPool;

type
  // An "expensive" object: the constructor simulates a costly
  // setup (think of a connection or a parser warming up).
  TExpensiveWorker = class
  private
    fId: Integer;
    fInUse: Boolean;
  public
    constructor Create;
    procedure Reset;
    function DoWork: Integer;
    property Id: Integer read fId;
    property InUse: Boolean read fInUse write fInUse;
  end;

var
  GNextId: Integer = 0;

constructor TExpensiveWorker.Create;
begin
  inherited Create;
  Inc(GNextId);
  fId := GNextId;
  fInUse := False;
  Sleep(50); // pretend the setup is expensive
  Writeln(Format('  [factory] built worker #%d', [fId]));
end;

procedure TExpensiveWorker.Reset;
begin
  fInUse := False;
end;

function TExpensiveWorker.DoWork: Integer;
begin
  Result := fId * 10;
end;

procedure DemoBorrowAndReturn;
var
  lPool: IObjectPool<TExpensiveWorker>;
  lW1, lW2, lW3: TExpensiveWorker;
begin
  Writeln('=== Borrow, use, return ===');

  // MaxSize=2, no shrinking (ShrinkTriggerSize=0).
  lPool := TPoolFactory.CreatePool<TExpensiveWorker>(2, 0, 0);

  Writeln('Pool created (max 2 instances).');
  Writeln('Idle objects right now: ', lPool.Size);

  lW1 := lPool.GetFromPool;
  Writeln('Borrowed worker #', lW1.Id, ' -> result ', lW1.DoWork);

  lW2 := lPool.GetFromPool;
  Writeln('Borrowed worker #', lW2.Id, ' -> result ', lW2.DoWork);

  // The pool is full now. Asking for a third without releasing
  // returns nil (or raises if we ask it to).
  lW3 := lPool.GetFromPool(False);
  Writeln('Third borrow with a full pool returned nil: ',
    BoolToStr(lW3 = nil, True));

  // Give the two workers back. They are NOT destroyed,
  // they go back on the idle stack.
  lPool.ReleaseToPool(lW1);
  lPool.ReleaseToPool(lW2);
  Writeln('Returned both. Idle objects now: ', lPool.Size);

  // Borrowing again reuses the existing instances,
  // no new "factory" line is printed.
  lW1 := lPool.GetFromPool;
  Writeln('Borrowed again, got recycled worker #', lW1.Id);
  lPool.ReleaseToPool(lW1);
end;

procedure DemoResetHook;
var
  lPool: TObjectPool<TExpensiveWorker>;
  lW: TExpensiveWorker;
begin
  Writeln;
  Writeln('=== OnResetState hook ===');

  // Here we use the concrete class so we can set OnResetState.
  lPool := TObjectPool<TExpensiveWorker>.Create(4, 0, 0,
    function: TExpensiveWorker
    begin
      Result := TExpensiveWorker.Create;
    end);

  lPool.OnResetState :=
    procedure(Obj: TExpensiveWorker)
    begin
      Writeln('  [reset] cleaning worker #', Obj.Id);
      Obj.Reset;
    end;

  lW := lPool.GetFromPool;
  lW.InUse := True;
  Writeln('Borrowed worker #', lW.Id, ' InUse=', BoolToStr(lW.InUse, True));
  lPool.ReleaseToPool(lW);
  Writeln('After release InUse=', BoolToStr(lW.InUse, True));
end;

procedure DemoThroughput;
var
  lPool: IObjectPool<TExpensiveWorker>;
  lW: TExpensiveWorker;
  lSW: TStopwatch;
  I: Integer;
begin
  Writeln;
  Writeln('=== Throughput: 1000 borrow/return cycles ===');

  lPool := TPoolFactory.CreatePool<TExpensiveWorker>(8, 0, 0);
  lSW := TStopwatch.StartNew;
  for I := 1 to 1000 do
  begin
    lW := lPool.GetFromPool;
    lW.DoWork;
    lPool.ReleaseToPool(lW);
  end;
  lSW.Stop;
  Writeln(Format('1000 cycles in %d ms, total instances ever built: %d',
    [lSW.ElapsedMilliseconds, GNextId]));
end;

begin
  try
    DemoBorrowAndReturn;
    DemoResetHook;
    DemoThroughput;
    Writeln;
    Writeln('Done.');
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
