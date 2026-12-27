{ SPDX-License-Identifier: GPL-2.0-or-later }
unit ScriptSelfTest;

{ Developer mode: querymole -u root -p ... -h ... -P ... --selftest-script out.txt
  Runs small scripts through the script panel on the connected server and checks what arrived there: every script leaves
  its results in the user variables @a, @b and @c. A script that is split in the wrong place gives a syntax error or
  leaves a variable unset. out.txt starts with "script ok" or "script failed". The scripts run in databases of their own
  (qbr_script_test, qbr$script_test), which are dropped again. tests/run-matrix.sh runs it on every server. }

{$mode delphi}

interface

procedure RunScriptSelftest(const ReportFile: String);

implementation

uses
  Classes, SysUtils, Forms, MySQLConnection, Options, ScriptPanel, DevTools,
  myx_types, myx_util_public_interface, myx_public_interface;

type
  TScriptCase = record
    Name, Script, Expected: String;   // Expected: @a,@b,@c with - for a variable that is not set
  end;

const
  LineEnd = #10;

  Cases: array[0..8] of TScriptCase = (
    (Name: 'default delimiter';
     Script: 'SET @a = 1; SET @b = 2;' + LineEnd + 'SET @c = 3;';
     Expected: '1,2,3'),
    // $ is no part of a name for the tokenizer (as in the original's Unicode unit), so $$ ends a word or a number
    (Name: '$$ directly after a number';
     Script: 'DELIMITER $$' + LineEnd + 'SET @a = 4$$ SET @b = 5$$' + LineEnd + 'SET @c = 6$$';
     Expected: '4,5,6'),
    (Name: '$$ directly after END';
     Script: 'DELIMITER $$' + LineEnd + 'CREATE PROCEDURE qbr_script_test.p()' + LineEnd + 'BEGIN' + LineEnd +
       '  SET @a = 7;' + LineEnd + '  SET @b = 8;' + LineEnd + 'END$$' + LineEnd + 'DELIMITER ;' + LineEnd +
       'CALL qbr_script_test.p();' + LineEnd + 'SET @c = 9;';
     Expected: '7,8,9'),
    (Name: '$ in a name';
     Script: 'SET @a$b = 10; SET @a = @a$b;' + LineEnd + 'SELECT 11 AS x$y INTO @b;' + LineEnd + 'SET @c = 12;';
     Expected: '10,11,12'),
    (Name: 'USE of a name with $';
     Script: 'USE qbr$script_test;' + LineEnd + 'SET @a = DATABASE();';
     Expected: 'qbr$script_test,-,-'),
    (Name: 'USE of a name with $, ended by $$';
     Script: 'DELIMITER $$' + LineEnd + 'USE qbr$script_test$$' + LineEnd + 'SET @a = DATABASE() $$';
     Expected: 'qbr$script_test,-,-'),
    // the tokenizer reads on when fewer than three characters are left at a number; the delimiter after it must still be
    // found where it is. A server takes a statement with its ; but not one with another delimiter
    (Name: 'number at the end of a line, one-character delimiter';
     Script: 'DELIMITER |' + LineEnd + 'SET @a = 1|' + LineEnd + 'SET @b = 1 + 2|' + LineEnd + 'SET @c = 3 |';
     Expected: '1,3,3'),
    (Name: 'number at the end of a line, then another line';
     Script: 'DELIMITER |' + LineEnd + 'SET @a =' + LineEnd + '1|' + LineEnd + 'SET @b = 2|' + LineEnd + 'SET @c = 34|';
     Expected: '1,2,34'),
    // what follows a USE on its line is run, too (the original takes it for another change of the schema)
    (Name: 'statements after USE on the same line';
     Script: 'SET @a = 1; USE qbr_script_test; SET @b = DATABASE(); USE qbr$script_test; SET @c = DATABASE();';
     Expected: '1,qbr_script_test,qbr$script_test')
  );

procedure Execute(Conn: TMySQLConn; const Sql: WideString);
begin
  if myx_mysql_query(Conn.MySQL, Sql) <> 0 then
    raise Exception.Create(UTF8Encode(Sql) + ': ' + myx_mysql_error(Conn.MySQL));
end;

function Variables(Conn: TMySQLConn): String;
var
  RS: PMYX_RESULTSET;
  Error: MYX_LIB_ERROR;
  Field: PMYX_RS_FIELD;
begin
  Error := MYX_NO_ERROR;
  RS := myx_query_execute(Conn.MySQL, 'SELECT CONCAT(IFNULL(@a, ''-''), '','', IFNULL(@b, ''-''), '','', IFNULL(@c, ''-''))',
    0, nil, @Error, nil, nil, nil, nil);
  if RS = nil then
    raise Exception.Create('cannot read the variables');
  try
    Field := PMYX_RS_FIELD(PMYX_RS_ROW(RS^.rows)^.fields);
    SetString(Result, Field^.value, Field^.value_length);
  finally
    myx_query_free_resultset(RS);
  end;
end;

procedure RunCases(Conn: TMySQLConn; Failures: TStringList);
var
  Form: TForm;
  Panel: TScriptPanel;
  I: Integer;
  Got: String;
begin
  EnsureMainForm;
  Form := TForm.CreateNew(nil);
  try
    Form.SetBounds(0, 0, 800, 600);
    for I := Low(Cases) to High(Cases) do
    begin
      Execute(Conn, 'SET @a = NULL, @b = NULL, @c = NULL');
      Panel := TScriptPanel.Create(Form, MYXCommonOptionProvider, Conn);
      try
        Panel.Parent := Form;
        Panel.ScriptEditor.Content.Text := UTF8Decode(Cases[I].Script);
        Panel.ExecuteScript([exoStartOver]);
      finally
        Panel.Free;
      end;
      Got := Variables(Conn);
      if Got <> Cases[I].Expected then
        Failures.Add(Format('%s: %s instead of %s', [Cases[I].Name, Got, Cases[I].Expected]));
    end;
  finally
    Form.Free;
  end;
end;

procedure RunScriptSelftest(const ReportFile: String);
var
  Conn: TMySQLConn;
  Failures: TStringList;
begin
  Failures := TStringList.Create;
  Conn := TMySQLConn.Create(nil);
  try
    try
      if Conn.ConnectToServer(True, True, False) <> 1 then
        raise Exception.Create('not connected');
      Execute(Conn, 'DROP DATABASE IF EXISTS qbr_script_test');
      Execute(Conn, 'DROP DATABASE IF EXISTS `qbr$script_test`');
      Execute(Conn, 'CREATE DATABASE qbr_script_test');
      Execute(Conn, 'CREATE DATABASE `qbr$script_test`');
      try
        RunCases(Conn, Failures);
      finally
        Execute(Conn, 'DROP DATABASE qbr_script_test');
        Execute(Conn, 'DROP DATABASE `qbr$script_test`');
      end;
    except
      on E: Exception do
        Failures.Add('exception ' + E.ClassName + ': ' + E.Message);
    end;
    if Failures.Count = 0 then
      Failures.Add(Format('script ok: %d cases', [Length(Cases)]))
    else
      Failures[0] := 'script failed: ' + Failures[0];
    Failures.SaveToFile(ReportFile);
  finally
    Conn.Free;
    Failures.Free;
  end;
end;

end.
