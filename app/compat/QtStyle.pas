{ SPDX-License-Identifier: GPL-2.0-or-later }
unit QtStyle;

{$mode delphi}

// Port: under the Qt6 widgetset the program draws with Qt's Fusion style and its standard (light) palette, whatever
// the desktop sets (ADR-0045). The forms are fixed pixel layouts made for one look; a bundled Qt cannot load the
// desktop's style plugins anyway, and a dark palette would not match the program's own colours (result grid,
// editor, gradients). Other widgetsets are left alone.
//
// The lists of combo boxes show their rows without any spacing in Fusion (as tight as the original's on Windows); next
// to the drop-down menus' 25 pixel items they looked squeezed. UseFusionStyle gives them a few pixels with an
// application style sheet that applies to those lists only.
//
// ScopeTabSizeStyleSheets: the Qt6 widgetset implements TabHeight/TabWidth of a page control with the style sheet
// "QTabBar::tab { height: Hpx; width: Wpx; }" on the page control, with width 0 when only the height is set. Style
// sheets apply to all child widgets, so every page control on its pages got tabs of width 0, i.e. no tabs (options
// dialog, Connections page: "Connection Parameters"/"Advanced Parameters" could not be reached). The rule is limited
// to the control's own tab bar here, and a size of 0 is left out.
//
// AdjustMenuBar: the Qt6 widgetset makes the menu bar a child widget of the main window, so it inherits the
// form's font (the small Tahoma of the layouts), and Fusion adds only a few pixels to the text height of menu bar
// entries: the bar was 16 pixels high above drop-down menus with 25 pixel items and looked squeezed. Menu bars in the
// original (Windows) and under GTK2 use the system's menu font, independent of the form, and are about 20 pixels
// high. The bar gets the application's font (set by UseFusionStyle) explicitly, ending the inheritance from the
// form, and more padding for its entries (about 22 pixels).

interface

uses
  Classes, Forms;

procedure UseFusionStyle;
procedure ScopeTabSizeStyleSheets(Form: TCustomForm);
procedure AdjustMenuBar(Form: TCustomForm);

implementation

uses
  SysUtils, ComCtrls{$IFDEF LCLQT6}, qt6, qtwidgets{$ENDIF};

{$IFDEF LCLQT6}
// Fusion's light palette, written out: Style.standardPalette follows the desktop's colour scheme since Qt 6.5 and
// gave a dark window where the system is in dark mode (seen on Windows 11).
procedure SetLightPalette;
type
  TEntry = record
    Role: Cardinal;
    Normal, Disabled: Cardinal;   // $RRGGBB
  end;
const
  Entries: array[0..20] of TEntry = (
    (Role: 0;  Normal: $000000; Disabled: $BEBEBE),   // WindowText
    (Role: 1;  Normal: $EFEFEF; Disabled: $EFEFEF),   // Button
    (Role: 2;  Normal: $FFFFFF; Disabled: $FFFFFF),   // Light
    (Role: 3;  Normal: $CACACA; Disabled: $CACACA),   // Midlight
    (Role: 4;  Normal: $9F9F9F; Disabled: $BEBEBE),   // Dark
    (Role: 5;  Normal: $B8B8B8; Disabled: $B8B8B8),   // Mid
    (Role: 6;  Normal: $000000; Disabled: $BEBEBE),   // Text
    (Role: 7;  Normal: $FFFFFF; Disabled: $FFFFFF),   // BrightText
    (Role: 8;  Normal: $000000; Disabled: $BEBEBE),   // ButtonText
    (Role: 9;  Normal: $FFFFFF; Disabled: $EFEFEF),   // Base
    (Role: 10; Normal: $EFEFEF; Disabled: $EFEFEF),   // Window
    (Role: 11; Normal: $767676; Disabled: $B1B1B1),   // Shadow
    (Role: 12; Normal: $308CC6; Disabled: $919191),   // Highlight
    (Role: 13; Normal: $FFFFFF; Disabled: $FFFFFF),   // HighlightedText
    (Role: 14; Normal: $0000FF; Disabled: $0000FF),   // Link
    (Role: 15; Normal: $FF00FF; Disabled: $FF00FF),   // LinkVisited
    (Role: 16; Normal: $F7F7F7; Disabled: $F7F7F7),   // AlternateBase
    (Role: 18; Normal: $FFFFDC; Disabled: $FFFFDC),   // ToolTipBase
    (Role: 19; Normal: $000000; Disabled: $000000),   // ToolTipText
    (Role: 20; Normal: $808080; Disabled: $BEBEBE),   // PlaceholderText
    (Role: 21; Normal: $308CC6; Disabled: $919191));  // Accent (Qt 6.6)
var
  Palette: QPaletteH;
  I: Integer;

  procedure SetColor(Group, Role, RGB: Cardinal);
  var
    Color: TQColor;
  begin
    QColor_fromRgb(@Color, Integer((RGB shr 16) and $FF), Integer((RGB shr 8) and $FF), Integer(RGB and $FF), 255);
    QPalette_setColor(Palette, Group, Role, @Color);
  end;

begin
  Palette := QPalette_Create;
  try
    for I := Low(Entries) to High(Entries) do
    begin
      SetColor(0, Entries[I].Role, Entries[I].Normal);     // active
      SetColor(1, Entries[I].Role, Entries[I].Disabled);
      SetColor(2, Entries[I].Role, Entries[I].Normal);     // inactive
    end;
    QApplication_setPalette(Palette);
  finally
    QPalette_Destroy(Palette);
  end;
end;
{$ENDIF}

procedure UseFusionStyle;

{$IFDEF LCLQT6}
const
  // the lists of combo boxes: some spacing around the rows, and the selection, which Fusion no longer draws once a
  // rule applies to the rows
  ComboListSheet = 'QComboBox QAbstractItemView::item { padding: 3px 2px; } ' +
    'QComboBox QAbstractItemView::item:selected { background: palette(highlight); color: palette(highlighted-text); }';

var
  Name, Sheet, Family: WideString;
  Style: QStyleH;
  Font: QFontH;
{$ENDIF}

begin
  {$IFDEF LCLQT6}
  // spike: QBR_QT_STYLE picks another Qt style (e.g. windows11, windowsvista) to compare; Fusion is the default (ADR-0045)
  Name := WideString(GetEnvironmentVariable('QBR_QT_STYLE'));
  if Name = '' then
    Name := 'Fusion';
  Style := QStyleFactory_create(@Name);
  if Style = nil then
    Exit;
  QApplication_setStyle(Style);   // the application takes ownership
  SetLightPalette;
  // points are 96 to the inch everywhere (macOS counts 72); the desktop's scale applies on top of that
  QCoreApplication_setAttribute(QtAA_Use96Dpi, True);
  // one font for the menus, message boxes and tool tips on every platform instead of the system's: the Tahoma that
  // ships with the program, 11 pixels as in the original on Windows XP
  Font := QFont_Create;
  try
    Family := 'Tahoma';
    QFont_setFamily(Font, @Family);
    QFont_setPixelSize(Font, 11);
    // glyphs are hinted vertically only, as fontconfig sets it on Linux: FreeType on Windows would also hint them
    // horizontally, which made texts a few percent wider there; fonts created later start from this one
    QFont_setHintingPreference(Font, QFontPreferVerticalHinting);
    QApplication_setFont(Font);    // without a class name: replaces the platform's per class fonts too
  finally
    QFont_Destroy(Font);
  end;
  Sheet := ComboListSheet;
  QApplication_setStyleSheet(QApplicationH(QCoreApplication_instance), @Sheet);
  {$ENDIF}
end;

procedure ScopeTabSizeStyleSheets(Form: TCustomForm);

{$IFDEF LCLQT6}
var
  I: Integer;
  PC: TPageControl;
  Rule, Sheet, ObjName: WideString;
{$ENDIF}

begin
  {$IFDEF LCLQT6}
  for I := 0 to Form.ComponentCount - 1 do
    if Form.Components[I] is TPageControl then
    begin
      PC := TPageControl(Form.Components[I]);
      if (PC.TabHeight <= 0) and (PC.TabWidth <= 0) then
        Continue;
      PC.HandleNeeded;
      Rule := '';
      if PC.TabHeight > 0 then
        Rule := Rule + WideFormat('height: %dpx; ', [PC.TabHeight]);
      if PC.TabWidth > 0 then
        Rule := Rule + WideFormat('width: %dpx; ', [PC.TabWidth]);
      ObjName := WideString('qbr_' + Form.Name + '_' + PC.Name);
      QObject_setObjectName(TQtTabWidget(PC.Handle).Widget, @ObjName);
      Sheet := 'QTabWidget#' + ObjName + ' > QTabBar::tab { ' + Rule + '}';
      TQtTabWidget(PC.Handle).StyleSheet := Sheet;
    end;
  {$ENDIF}
end;

procedure AdjustMenuBar(Form: TCustomForm);

{$IFDEF LCLQT6}
const
  // more spacing than Fusion gives menu bar entries, and the selection, which Fusion no longer draws once a rule applies
  MenuBarSheet = 'QMenuBar::item { padding: 4px 8px; background: transparent; } ' +
    'QMenuBar::item:selected, QMenuBar::item:pressed { background: palette(highlight); color: palette(highlighted-text); }';

var
  Bar: TQtMenuBar;
  Font: QFontH;
{$ENDIF}

begin
  {$IFDEF LCLQT6}
  if (Form = nil) or (Form.Menu = nil) then
    Exit;
  Form.HandleNeeded;
  Bar := TQtMainWindow(Form.Handle).MenuBar;
  if Bar = nil then
    Exit;
  Font := QFont_Create;
  try
    QApplication_font(Font, PAnsiChar('QMenuBar'));
    QWidget_setFont(Bar.Widget, Font);
  finally
    QFont_Destroy(Font);
  end;
  Bar.StyleSheet := MenuBarSheet;
  {$ENDIF}
end;

end.
