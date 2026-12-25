{ SPDX-License-Identifier: GPL-2.0-or-later }
{ Where the program finds its runtime files (XML, doc, fonts, locale; tools/prepare_runtime.py). The original looked
  next to the executable, and so does the port on Windows and Linux. In a macOS application bundle (ADR-0059) the
  executable is Contents/MacOS/querymole and the files are in Contents/Resources, since code signing expects only
  code in Contents/MacOS. }
unit AppPaths;

{$mode objfpc}{$H+}

interface

// Folder of the runtime files, with a trailing path delimiter.
function RuntimeDir: String;

{$IFDEF DARWIN}
// Contents/Frameworks of the application bundle, or '' when the program does not run from a bundle.
function BundleFrameworksDir: String;

// Points Connector/C at the authentication plugins in the bundle (MARIADB_PLUGIN_DIR, as the AppImage's AppRun
// does on Linux), unless the variable is set already. Call before the first connection.
procedure UseBundledClientPlugins;
{$ENDIF}

implementation

uses
  SysUtils{$IFDEF DARWIN}, ctypes{$ENDIF};

{$IFDEF DARWIN}
function setenv(name, value: PChar; overwrite: cint): cint; cdecl; external 'c';

function BundleContentsDir: String;
const
  Tail = 'Contents/MacOS/';
var
  ExeDir: String;
begin
  Result := '';
  ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  if (Length(ExeDir) > Length(Tail)) and (Copy(ExeDir, Length(ExeDir) - Length(Tail) + 1, Length(Tail)) = Tail) and
    DirectoryExists(ExeDir + '../Resources') then
    Result := ExpandFileName(ExeDir + '..') + PathDelim;
end;

function BundleFrameworksDir: String;
begin
  Result := BundleContentsDir;
  if Result <> '' then
    Result := Result + 'Frameworks' + PathDelim;
end;

procedure UseBundledClientPlugins;
var
  Dir: String;
begin
  Dir := BundleFrameworksDir;
  if (Dir = '') or (GetEnvironmentVariable('MARIADB_PLUGIN_DIR') <> '') then
    Exit;
  Dir := Dir + 'mariadb' + PathDelim + 'plugin';
  if DirectoryExists(Dir) then
    setenv('MARIADB_PLUGIN_DIR', PChar(Dir), 1);
end;
{$ENDIF}

function RuntimeDir: String;
begin
  {$IFDEF DARWIN}
  Result := BundleContentsDir;
  if Result <> '' then
  begin
    Result := Result + 'Resources' + PathDelim;
    Exit;
  end;
  {$ENDIF}
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
end;

end.
