{ SPDX-License-Identifier: GPL-2.0-or-later }
unit ModernLook;

{$mode delphi}

// Port: PROTOTYPE of a flatter look for the dialogs, for comparison with the original's. Off unless the environment
// variable QBR_MODERN_DIALOGS is set; only the Qt6 build has it. No control moves.

interface

uses
  Controls, ComCtrls, ExtCtrls, StdCtrls, Forms;

function ModernDialogs: Boolean;

// a plain, larger title with a thin line under it instead of the gradient bar
procedure FlattenHeader(Header: TPanel; Title: TLabel; const Decoration: array of TControl);

// the pages lose their frame
procedure FlattenPages(Pages: TPageControl);

// group boxes lose their side frames: a bold caption and a line remain
procedure FlattenGroupBoxes(Form: TCustomForm);

implementation

uses
  SysUtils, Classes, Graphics{$IFDEF LCLQT6}, qt6, qtwidgets{$ENDIF};

type
  TControlAccess = class(TControl);

const
  LineColor = TColor($00CCCCCC);

function ModernDialogs: Boolean;
begin
  Result := {$IFDEF LCLQT6}GetEnvironmentVariable('QBR_MODERN_DIALOGS') <> ''{$ELSE}False{$ENDIF};
end;

procedure FlattenHeader(Header: TPanel; Title: TLabel; const Decoration: array of TControl);
var
  I: Integer;
  Line: TShape;
begin
  for I := 0 to High(Decoration) do
    Decoration[I].Visible := False;
  Header.Color := clBtnFace;
  Title.Left := 0;
  Title.Top := 0;
  Title.Font.Height := -16;
  Line := TShape.Create(Header);
  Line.Parent := Header;
  Line.Pen.Style := psClear;
  Line.Brush.Color := LineColor;
  Line.SetBounds(0, Header.Height - 2, Header.Width, 2);
  Line.Anchors := [akLeft, akTop, akRight];
end;

procedure FlattenPages(Pages: TPageControl);
begin
  {$IFDEF LCLQT6}
  Pages.HandleNeeded;
  QTabWidget_setDocumentMode(QTabWidgetH(TQtTabWidget(Pages.Handle).Widget), True);
  {$ENDIF}
end;

procedure FlattenGroupBoxes(Form: TCustomForm);
var
  I, J: Integer;
  Box: TGroupBox;
  {$IFDEF LCLQT6}
  Name, Sheet: WideString;
  {$ENDIF}
begin
  for I := 0 to Form.ComponentCount - 1 do
    if Form.Components[I] is TGroupBox then
    begin
      Box := TGroupBox(Form.Components[I]);
      // the children keep their own weight when the caption turns bold
      for J := 0 to Box.ControlCount - 1 do
        TControlAccess(Box.Controls[J]).ParentFont := False;
      Box.Font.Style := [fsBold];
      {$IFDEF LCLQT6}
      Box.HandleNeeded;
      // Fusion keeps the frame of a flat group box, so a style sheet draws the line; by object name only, since style
      // sheets also apply to child widgets
      Name := WideString('qbr_group_' + Box.Name);
      QObject_setObjectName(TQtGroupBox(Box.Handle).Widget, @Name);
      Sheet := 'QGroupBox#' + Name + ' { border: 0; border-top: 1px solid #cccccc; margin-top: 8px; padding-top: 7px; } ' +
        'QGroupBox#' + Name + '::title { subcontrol-origin: margin; left: 0; padding-right: 6px; }';
      TQtGroupBox(Box.Handle).StyleSheet := Sheet;
      {$ENDIF}
    end;
end;

end.
