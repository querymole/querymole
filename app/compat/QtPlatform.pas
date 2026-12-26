{ SPDX-License-Identifier: GPL-2.0-or-later }
unit QtPlatform;

{$mode delphi}

// Port: what Qt has to know before the QApplication exists, so that the Qt6 build draws the same on Windows, Linux
// and macOS. The LCL creates the QApplication while the unit Interfaces is initialised: this unit must stand before
// Interfaces in the program's uses clause and must not use the LCL itself.
//
// Rendering: Linux draws text with FreeType; Windows and macOS would use their own engines, with other glyph widths.
// Both of their Qt platform plugins can use FreeType instead.
//
// Scaling: the LCL asks Qt to round the desktop's scale to whole steps (150 % became 200 %). Passed through, the
// window has the size the desktop asks for, on every platform. The variable overrides the LCL's setting. The dots per
// inch of the fonts are fixed elsewhere (QtStyle: AA_Use96Dpi); QT_FONT_DPI would not do, since on macOS, which counts
// 72, it scales the whole user interface by 96/72.
//
// Dark mode: the program is light only (unit QtStyle). On a Windows set to dark, Fusion drew check boxes without a
// frame although the palette is set; darkmode=0 keeps the platform plugin from following the desktop.
//
// A variable the user has set is not overwritten.

interface

implementation

{$IFDEF LCLQT6}
uses
  SysUtils;

// Qt reads these with the C library's getenv: SetEnvironmentVariable of the Windows API would not reach it
{$IFDEF MSWINDOWS}
function _putenv_s(Name, Value: PAnsiChar): Integer; cdecl; external 'ucrtbase.dll';   // MSYS2 UCRT64 (ADR-0060)
{$ELSE}
function setenv(Name, Value: PAnsiChar; Overwrite: Integer): Integer; cdecl; external 'c';
{$ENDIF}

procedure SetDefault(const Name, Value: AnsiString);
begin
  if GetEnvironmentVariable(String(Name)) <> '' then
    Exit;
  {$IFDEF MSWINDOWS}
  _putenv_s(PAnsiChar(Name), PAnsiChar(Value));
  {$ELSE}
  setenv(PAnsiChar(Name), PAnsiChar(Value), 1);
  {$ENDIF}
end;

initialization
  SetDefault('QT_SCALE_FACTOR_ROUNDING_POLICY', 'PassThrough');
  {$IFDEF MSWINDOWS}
  SetDefault('QT_QPA_PLATFORM', 'windows:fontengine=freetype:darkmode=0');
  {$ENDIF}
  {$IFDEF DARWIN}
  SetDefault('QT_QPA_PLATFORM', 'cocoa:fontengine=freetype');
  {$ENDIF}
{$ENDIF}
end.
