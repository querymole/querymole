{ SPDX-License-Identifier: GPL-2.0-or-later }
unit test_connect;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, myx_types, myx_util_public_interface, myx_public_interface, DbSpec, DbSpec.Types, DbSpecSupport;

type
  TConnectTest = class(TTestCase)
  private
    function Env(const Name, Default: string): string;
    procedure FillConnection(var Conn: MYX_USER_CONNECTION; const User, Pwd, Host: AnsiString);
  published
    procedure TestInterfaceVersion;
    procedure TestConnectAndSelectVersion;
    procedure TestDetectedVersionMatchesServer;
    procedure TestDetectedProfileMatchesServer;
    procedure TestWrongPasswordFails;
    procedure TestMissingSchemaStillConnects;
    procedure TestUnreachableHostWaitsOnce;
    procedure TestFourByteCharactersSurvive;
  end;

implementation

function TConnectTest.Env(const Name, Default: string): string;
begin
  Result := GetEnvironmentVariable(Name);
  if Result = '' then
    Result := Default;
end;

procedure TConnectTest.FillConnection(var Conn: MYX_USER_CONNECTION;
  const User, Pwd, Host: AnsiString);
begin
  FillChar(Conn, SizeOf(Conn), 0);
  Conn.connection_type := MYX_MYSQL_CONN;
  Conn.storage_type := MYX_FAVORITE_USER_CONNECTION;
  Conn.username := PAnsiChar(User);
  Conn.password := PAnsiChar(Pwd);
  Conn.hostname := PAnsiChar(Host);
  Conn.port := StrToInt(Env('QBR_TEST_PORT', '33306'));
  Conn.schema := nil;
end;

procedure TConnectTest.TestInterfaceVersion;
begin
  AssertTrue('library reports an interface version', myx_get_public_interface_version > 0);
end;

procedure TConnectTest.TestConnectAndSelectVersion;
var
  Conn: MYX_USER_CONNECTION;
  User, Pwd, Host: AnsiString;
  My: PMYSQL;
  Err: MYX_LIB_ERROR;
  Rs: PMYX_RESULTSET;
  Value: AnsiString;
begin
  User := Env('QBR_TEST_USER', 'root');
  Pwd := Env('QBR_TEST_PASSWORD', 'qbr-test');
  Host := Env('QBR_TEST_HOST', '127.0.0.1');
  FillConnection(Conn, User, Pwd, Host);

  My := myx_mysql_init;
  AssertNotNull('myx_mysql_init', My);
  try
    AssertEquals('connect (' + myx_mysql_error(My) + ')', 0, myx_connect_to_instance(@Conn, My));

    Err := MYX_NO_ERROR;
    Rs := myx_query_execute(My, 'SELECT VERSION()', 0, nil, @Err, nil, nil, nil, nil);
    AssertNotNull('resultset', Rs);
    try
      AssertEquals('error code', MYX_NO_ERROR, Err);
      AssertEquals('columns', 1, Rs^.columns_num);
      AssertEquals('rows', 1, Rs^.rows_num);
      SetString(Value, Rs^.rows^.fields^.value, Rs^.rows^.fields^.value_length);
      AssertTrue('supported server version (>= 5.7), got ' + Value,
        (StrToIntDef(Copy(Value, 1, Pos('.', Value) - 1), 0) >= 8) or (Pos('5.7.', Value) = 1));
    finally
      myx_query_free_resultset(Rs);
    end;
  finally
    myx_mysql_close(My);
  end;
end;

// The backend's version checks (myx_get_mysql_*_version, mysql_*version_is_later_or_equal_than) must see the
// server's real version. MariaDB 10.x sends "5.5.5-10.x.y-MariaDB" in the handshake (ADR-0004); Connector/C strips
// the prefix, a client that does not would make every MariaDB look like 5.5.
procedure TConnectTest.TestDetectedVersionMatchesServer;
var
  Conn: MYX_USER_CONNECTION;
  My: PMYSQL;
  Err: MYX_LIB_ERROR;
  Rs: PMYX_RESULTSET;
  Value, Expected: AnsiString;
  Parts: TStringArray;
  Detected: string;
begin
  FillConnection(Conn, Env('QBR_TEST_USER', 'root'), Env('QBR_TEST_PASSWORD', 'qbr-test'),
    Env('QBR_TEST_HOST', '127.0.0.1'));
  My := myx_mysql_init;
  AssertNotNull('myx_mysql_init', My);
  try
    AssertEquals('connect (' + myx_mysql_error(My) + ')', 0, myx_connect_to_instance(@Conn, My));
    Err := MYX_NO_ERROR;
    Rs := myx_query_execute(My, 'SELECT VERSION()', 0, nil, @Err, nil, nil, nil, nil);
    AssertNotNull('resultset', Rs);
    try
      SetString(Value, Rs^.rows^.fields^.value, Rs^.rows^.fields^.value_length);
    finally
      myx_query_free_resultset(Rs);
    end;
    // "8.4.7", "10.11.19-MariaDB-ubu2204": the first three numbers
    Parts := Copy(Value, 1, Pos('-', Value + '-') - 1).Split(['.']);
    AssertTrue('VERSION() has three parts: ' + Value, Length(Parts) >= 3);
    Expected := Parts[0] + '.' + Parts[1] + '.' + Parts[2];
    Detected := Format('%d.%d.%d', [myx_get_mysql_major_version(My), myx_get_mysql_minor_version(My),
      myx_get_mysql_release(My)]);
    AssertEquals('version seen by the backend (server: ' + Value + ')', Expected, Detected);
    AssertEquals('later or equal than 5.7', 1, mysql_version_is_later_or_equal_than(My, 5, 7));
    AssertEquals('later or equal than itself', 1, mysql_full_version_is_later_or_equal_than(My,
      StrToInt(Parts[0]), StrToInt(Parts[1]), StrToInt(Parts[2])));
    AssertEquals('not later than the next major', 0, mysql_version_is_later_or_equal_than(My,
      StrToInt(Parts[0]) + 1, 0));
  finally
    myx_mysql_close(My);
  end;
end;

// libdbspec's detection (ADR-0058) must name the server's kind and the version Connector/C reports. Needs libdbspec and
// db-specs.json (DBSPEC_LIBRARY, DBSPEC_BUNDLE, or next to the test program); skipped without them, as the program is.
procedure TConnectTest.TestDetectedProfileMatchesServer;
var
  Conn: MYX_USER_CONNECTION;
  My: PMYSQL;
  Found: TDbDetected;
  Version, Expected: string;
begin
  LoadDbSpec;
  if Specs = nil then
  begin
    Ignore('libdbspec or db-specs.json not available');
    Exit;
  end;
  FillConnection(Conn, Env('QBR_TEST_USER', 'root'), Env('QBR_TEST_PASSWORD', 'qbr-test'),
    Env('QBR_TEST_HOST', '127.0.0.1'));
  My := myx_mysql_init;
  AssertNotNull('myx_mysql_init', My);
  try
    AssertEquals('connect (' + myx_mysql_error(My) + ')', 0, myx_connect_to_instance(@Conn, My));
    Found := DetectServer(My);
    Version := myx_get_mysql_full_version(My);
    AssertTrue('a server was detected (server: ' + Version + ')', Found.Found);
    Expected := Format('%d.%d.%d', [myx_get_mysql_major_version(My), myx_get_mysql_minor_version(My),
      myx_get_mysql_release(My)]);
    AssertTrue('engine is mysql or mariadb: ' + Found.Engine, (Found.Engine = 'mysql') or (Found.Engine = 'mariadb'));
    AssertEquals('MariaDB is named as such (server: ' + Version + ')', Pos('MariaDB', Version) > 0,
      Found.Engine = 'mariadb');
    AssertEquals('version (server: ' + Version + ')', Expected,
      Format('%d.%d.%d', [Found.Major, Found.Minor, Found.Patch]));
  finally
    myx_mysql_close(My);
  end;
end;

procedure TConnectTest.TestWrongPasswordFails;
var
  Conn: MYX_USER_CONNECTION;
  My: PMYSQL;
begin
  FillConnection(Conn, Env('QBR_TEST_USER', 'root'), 'definitely-wrong', Env('QBR_TEST_HOST', '127.0.0.1'));
  My := myx_mysql_init;
  try
    AssertTrue('connect with wrong password must fail', myx_connect_to_instance(@Conn, My) <> 0);
  finally
    myx_mysql_close(My);
  end;
end;

// a schema that does not exist leaves the connection without a default schema (the original's second attempt; since
// 2026-12-25 the schema is selected after connecting, so the refused login with TLS cannot end as 2006)
procedure TConnectTest.TestMissingSchemaStillConnects;
var
  Conn: MYX_USER_CONNECTION;
  User, Pwd, Host, Schema: AnsiString;
  My: PMYSQL;
  R: Integer;
begin
  User := Env('QBR_TEST_USER', 'root');
  Pwd := Env('QBR_TEST_PASSWORD', 'qbr-test');
  Host := Env('QBR_TEST_HOST', '127.0.0.1');
  Schema := 'qbr_no_such_schema';
  FillConnection(Conn, User, Pwd, Host);
  Conn.schema := PAnsiChar(Schema);
  My := myx_mysql_init;
  try
    // the result first: the message is built before AssertEquals runs, and would show the error of no attempt yet
    R := myx_connect_to_instance(@Conn, My);
    AssertEquals('connect without the missing schema (' + IntToStr(myx_mysql_errno(My)) + ' ' +
      myx_mysql_error(My) + ')', 0, R);
  finally
    myx_mysql_close(My);
  end;
end;

// A host that never answers costs one connect timeout, not two (2026-11-21; before, every failed connect was tried
// twice; since 2026-12-25 there is only one attempt). 192.0.2.1 is TEST-NET-1, never routed.
procedure TConnectTest.TestUnreachableHostWaitsOnce;
var
  Conn: MYX_USER_CONNECTION;
  User, Pwd, Host, Schema, Timeout: AnsiString;
  Options: array[0..0] of PAnsiChar;
  My: PMYSQL;
  Start: QWord;
begin
  User := 'root';
  Pwd := 'x';
  Host := '192.0.2.1';
  Schema := 'mysql';
  Timeout := 'CONNECT_TIMEOUT=2';
  FillConnection(Conn, User, Pwd, Host);
  Conn.port := 3306;
  Conn.schema := PAnsiChar(Schema);
  Options[0] := PAnsiChar(Timeout);
  Conn.advanced_options := @Options[0];
  Conn.advanced_options_num := 1;
  My := myx_mysql_init;
  try
    Start := GetTickCount64;
    AssertTrue('must fail', myx_connect_to_instance(@Conn, My) <> 0);
    AssertTrue(Format('one attempt of 2 s, took %d ms', [GetTickCount64 - Start]), GetTickCount64 - Start < 3500);
  finally
    myx_mysql_close(My);
  end;
end;

// The connection uses utf8mb4 (ADR-0056); with utf8 (utf8mb3) a 4-byte character such as an emoji came back as '?'.
procedure TConnectTest.TestFourByteCharactersSurvive;
var
  Conn: MYX_USER_CONNECTION;
  My: PMYSQL;
  Err: MYX_LIB_ERROR;
  Rs: PMYX_RESULTSET;
  Value, Emoji: AnsiString;
begin
  FillConnection(Conn, Env('QBR_TEST_USER', 'root'), Env('QBR_TEST_PASSWORD', 'qbr-test'),
    Env('QBR_TEST_HOST', '127.0.0.1'));
  My := myx_mysql_init;
  AssertNotNull('myx_mysql_init', My);
  try
    AssertEquals('connect (' + myx_mysql_error(My) + ')', 0, myx_connect_to_instance(@Conn, My));
    Err := MYX_NO_ERROR;
    Emoji := Chr($F0) + Chr($9F) + Chr($98) + Chr($80); // U+1F600, built from bytes (a #$F0 literal would be re-encoded)
    Rs := myx_query_execute(My, 'SELECT ''' + Emoji + ''' AS e, CHAR_LENGTH(''' + Emoji + ''') AS n',
      0, nil, @Err, nil, nil, nil, nil);
    AssertNotNull('resultset', Rs);
    try
      AssertEquals('error code', MYX_NO_ERROR, Err);
      SetString(Value, Rs^.rows^.fields^.value, Rs^.rows^.fields^.value_length);
      AssertTrue('emoji comes back unchanged, got ' + IntToStr(Length(Value)) + ' bytes', Value = Emoji);
      SetString(Value, (Rs^.rows^.fields + 1)^.value, (Rs^.rows^.fields + 1)^.value_length);
      AssertEquals('the server counts one character', '1', Value);
    finally
      myx_query_free_resultset(Rs);
    end;
  finally
    myx_mysql_close(My);
  end;
end;

initialization
  RegisterTest(TConnectTest);

end.
