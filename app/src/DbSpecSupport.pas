// SPDX-License-Identifier: GPL-2.0-or-later
// Loads libdbspec and its bundle (ADR-0058). QueryMole runs without them: if the library or the bundle is
// missing or has another ABI, Specs stays nil and the program behaves as before.
unit DbSpecSupport;

{$mode delphi}

interface

uses
  DbSpec, DbSpec.Types, myx_types;

type
  TDbSpecTraceProc = procedure(const Msg: String);

var
  DbSpecTrace: TDbSpecTraceProc;   // set by the program (DevTools.Trace); tests leave it nil
  Specs: TDbSpecs;   // nil if libdbspec or db-specs.json is not available

// Called once at program start. Never raises.
procedure LoadDbSpec;
// The profile of the server behind an open connection (detection runs the queries the library names, read-only
// ones only). Returns nil if libdbspec is not loaded or the server is not recognised; the caller frees it.
function DetectProfile(MySQL: PMYSQL): TDbProfile;
// The same detection without the profile: engine and version (Found is False if there is no answer).
function DetectServer(MySQL: PMYSQL): TDbDetected;
// One line for the About dialog: "libdbspec 0.2.0 (MPL-2.0), bundle format 8" or "libdbspec: not loaded".
function DbSpecStatusLine: String;

implementation

uses
  SysUtils, DbSpec.Native, myx_util_public_interface, myx_public_interface;

var
  StatusLine: String = 'libdbspec: not loaded';

procedure Trace(const Msg: String);
begin
  if Assigned(DbSpecTrace) then
    DbSpecTrace(Msg);
end;

// Only statements that cannot write are run for detection (ADR-0058, decision 2).
function IsReadOnlyStatement(const Sql: String): Boolean;
var
  S: String;
begin
  S := UpperCase(TrimLeft(Sql));
  Result := (Pos('SELECT', S) = 1) or (Pos('SHOW', S) = 1) or (Pos('DESCRIBE', S) = 1) or (Pos('DESC ', S) = 1) or
    (Pos('EXPLAIN', S) = 1);
end;

// First column of the first row; DbNull if the query fails or returns nothing.
function FirstCell(MySQL: PMYSQL; const Sql: String): TDbValue;
var
  RS: PMYX_RESULTSET;
  ErrorCode: MYX_LIB_ERROR;
  Row: PMYX_RS_ROW;
  Field: PMYX_RS_FIELD;
begin
  Result := DbNull;
  ErrorCode := MYX_NO_ERROR;
  RS := myx_query_execute(MySQL, UTF8Decode(Sql), 0, nil, @ErrorCode, nil, nil, nil, nil);
  if RS = nil then
    Exit;
  try
    if (ErrorCode = MYX_NO_ERROR) and (RS^.columns_num > 0) and (RS^.rows_num > 0) then
    begin
      Row := PMYX_RS_ROW(RS^.rows);
      Field := PMYX_RS_FIELD(Row^.fields);
      if Field^.value <> nil then
      begin
        SetString(Result.Value, Field^.value, Field^.value_length);
        Result.IsNull := False;
      end;
    end;
  finally
    myx_query_free_resultset(RS);
  end;
end;

function DetectServer(MySQL: PMYSQL): TDbDetected;
var
  Queries: TDbDetectionQueryArray;
  Answers: array of TDbValue;
  I: Integer;
begin
  Result := Default(TDbDetected);
  if (Specs = nil) or (MySQL = nil) then
    Exit;
  try
    Queries := Specs.DetectionQueries('mysql');
    SetLength(Answers, Length(Queries));
    for I := 0 to High(Queries) do
      if Queries[I].IsHandshake then
        Answers[I] := DbValue(myx_get_mysql_full_version(MySQL))
      else if IsReadOnlyStatement(Queries[I].Sql) then
        Answers[I] := FirstCell(MySQL, Queries[I].Sql)
      else
      begin
        Trace('libdbspec: detection query refused (not read-only): ' + Queries[I].Sql);
        Answers[I] := DbNull;
      end;
    Result := Specs.Detect('mysql', Answers);
    if Result.Found then
      Trace(Format('libdbspec: detected %s %d.%d.%d', [Result.Engine, Result.Major, Result.Minor, Result.Patch]))
    else
      Trace('libdbspec: server not recognised');
  except
    on E: Exception do
    begin
      Trace('libdbspec: detection failed: ' + E.Message);
      Result := Default(TDbDetected);
    end;
  end;
end;

function DetectProfile(MySQL: PMYSQL): TDbProfile;
var
  Found: TDbDetected;
begin
  Result := nil;
  Found := DetectServer(MySQL);
  if not Found.Found then
    Exit;
  try
    Result := Specs.NewProfile(Found.Engine, Found.Major, Found.Minor, Found.Patch);
  except
    on E: Exception do
      Trace('libdbspec: profile failed: ' + E.Message);
  end;
end;

procedure LoadDbSpec;
var
  Bundle: String;
begin
  if Specs <> nil then
    Exit;
  if not DbSpecTryLoad then begin
    Trace('libdbspec: not loaded: ' + DbSpecLoadError);
    Exit;
  end;
  Bundle := GetEnvironmentVariable('DBSPEC_BUNDLE');
  if Bundle = '' then
    Bundle := ExtractFilePath(ParamStr(0)) + 'db-specs.json';
  try
    Specs := TDbSpecs.LoadFromFile(Bundle);
    StatusLine := 'libdbspec ' + DbSpecVersion + ' (MPL-2.0), bundle format ' + IntToStr(Specs.FormatVersion);
    Trace('libdbspec: ' + StatusLine);
  except
    on E: Exception do begin
      FreeAndNil(Specs);
      Trace('libdbspec: bundle ' + Bundle + ' not loaded: ' + E.Message);
    end;
  end;
end;

function DbSpecStatusLine: String;
begin
  Result := StatusLine;
end;

finalization
  Specs.Free;

end.
