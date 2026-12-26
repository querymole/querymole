unit OptionsEditor;

{$mode delphi}

// Copyright (C) 2003, 2004 MySQL AB
//
// This program is free software; you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation; either version 2 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program; if not, write to the Free Software
// Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA

interface

uses
  {$IFDEF LCLWIN32}Windows{$ELSE}{$IFDEF MSWINDOWS}Windows, {$ENDIF}LCLIntf, LCLType, WinAliases, Types{$ENDIF}, Messages, SysUtils, Variants, Classes, Graphics, Controls, TntForms,
  Dialogs, TntStdCtrls, TntExtCtrls, TntComCtrls, ComCtrls, ImgList, AuxFuncs,
  myx_util_public_interface, myx_public_interface, Grids, ValEdit,
  Options, PNGImage, MyxError, Forms, StdCtrls, ExtCtrls, TntClasses, SSHTunnelDialog, ConnectionTest, Menus;

type
  TOptionsForm = class(TTntForm)
    HeaderPnl: TTntPanel;
    HeaderImg: TTntImage;
    TitleLbl: TTntLabel;
    OptionTreeImageList: TImageList;
    OptionPageControl: TTntPageControl;
    GeneralTabSheet: TTabSheet;
    ConnectionsTabSheet: TTabSheet;
    GroupBox1: TTntGroupBox;
    ShowTipOfDayCBox: TTntCheckbox;
    StoreWindowsPosCBox: TTntCheckbox;
    GroupBox2: TTntGroupBox;
    CoverPnl: TTntPanel;
    CloseBtn: TTntButton;
    Label2: TTntLabel;
    ApplicationFontBtn: TTntButton;
    ConnsTreeView: TTntTreeView;
    ConnectionPageControl: TTntPageControl;
    ConnGeneralTabSheet: TTabSheet;
    ConnAdvTabSheet: TTabSheet;
    ConnectionLbl: TTntLabel;
    UsernameLbl: TTntLabel;
    PasswordLbl: TTntLabel;
    PortLbl: TTntLabel;
    HostnameLbl: TTntLabel;
    TypeLbl: TTntLabel;
    SchemataEdLbl: TTntLabel;
    PasswordEd: TTntEdit;
    PortEd: TTntEdit;
    TypeCBox: TTntComboBox;
    SchemataEd: TTntEdit;
    UsernameEd: TTntEdit;
    ConnectionEd: TTntEdit;
    HostnameEd: TTntEdit;
    Label1: TTntLabel;
    ConnMemo: TTntMemo;
    ApplyChangesBtn: TTntButton;
    DiscardChangesBtn: TTntButton;
    ConnValueListEditor: TValueListEditor;
    Label5: TTntLabel;
    AddConnectionButton: TTntButton;
    DeleteConnectionButton: TTntButton;
    SidebarScrollBox: TTntScrollbox;
    Panel1: TTntPanel;
    EditorsTabSheet: TTabSheet;
    GroupBox4: TTntGroupBox;
    EdTblShowSQLBeforeApplyingCBox: TTntCheckbox;
    EdTblAllColsNotNullCBox: TTntCheckbox;
    Label6: TTntLabel;
    EdTblPKAutoNamingEd: TTntComboBox;
    EdTblAllIntUnsignedCBox: TTntCheckbox;
    Label7: TTntLabel;
    EdTblIndexNamingEd: TTntComboBox;
    EdTblFKNamingEd: TTntComboBox;
    Label8: TTntLabel;
    Label9: TTntLabel;
    EdTblPKDatatypeEd: TTntComboBox;
    Label10: TTntLabel;
    DefaultDatatypeComboBox: TTntComboBox;
    HeaderBGShape: TTntShape;
    TntLabel1: TTntLabel;
    DataFontBtn: TTntButton;
    TntLabel2: TTntLabel;
    CodeFontBtn: TTntButton;
    Label3: TTntLabel;
    LanguageCBox: TTntComboBox;
    TntLabel3: TTntLabel;
    TntLabel4: TTntLabel;
    TntLabel5: TTntLabel;
    TntGroupBox1: TTntGroupBox;
    StorePasswordCBox: TTntCheckBox;
    PasswordStorageTypeLbl: TTntLabel;
    PasswordStorageTypeCBox: TTntComboBox;
    TntGroupBox2: TTntGroupBox;
    IgnoreWarningsList: TTntListBox;
    TntLabel6: TTntLabel;
    RemoveWarningFromIgnoreListBtn: TTntButton;
    TntLabel7: TTntLabel;
    DefaultFontLU: TTntComboBox;
    DefaultFontSizeLU: TTntComboBox;
    DataFontSizeLU: TTntComboBox;
    DataFontLU: TTntComboBox;
    CodeFontLU: TTntComboBox;
    CodeFontSizeLU: TTntComboBox;
    CodeFontWidthLU: TTntComboBox;
    DisableTransparencyEffectsCBox: TTntCheckBox;
    TntLabel8: TTntLabel;
    TntLabel9: TTntLabel;
    TntLabel10: TTntLabel;
    TntLabel11: TTntLabel;
    DefaultStorageEngineLU: TTntComboBox;
    Label4: TLabel;
    GroupBox3: TGroupBox;
    KeepRoutineEditorOnTopCBox: TCheckBox;
    CloneConnectionButton: TTntButton;

    constructor Create(AOwner: TComponent; ApplOptionForm: TApplicationOptionsForm); reintroduce;
    destructor Destroy; override;

    procedure FormCreate(Sender: TObject);
    procedure FitCaptions;
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);

    procedure ShowOptionPage(PageNr: Integer);
    procedure OptionImgClick(Sender: TObject);
    procedure OptionsShow(Sender: TObject);
    procedure AddOptionPage(IconName: WideString; TopPos: Integer;
      PageNr: Integer; PageTitle: WideString);
    procedure BuildOptionSideBar;

    procedure CloseBtnClick(Sender: TObject);
    procedure OptionTreeViewChange(Sender: TObject; Node: TTreeNode);
    procedure OptionPageControlChange(Sender: TObject);

    procedure LoadPageData(PageNr: Integer);
    procedure DoPageContentChanged(Sender: TObject);
    procedure ApplyChanges;
    function DiscardChanges(ConfirmDiscard: Boolean = True): Boolean; virtual;

    procedure OptionTreeViewChanging(Sender: TObject; Node: TTreeNode;
      var AllowChange: Boolean);
    procedure ApplyChangesBtnClick(Sender: TObject);
    procedure DiscardChangesBtnClick(Sender: TObject);
    procedure ConnsTreeViewChanging(Sender: TObject; Node: TTreeNode;
      var AllowChange: Boolean); virtual;
    procedure DeleteConnectionButtonClick(Sender: TObject); virtual;

    procedure AddConnection(UserConn: TMYX_USER_CONNECTION = nil); virtual;
    procedure AddConnectionButtonClick(Sender: TObject);

    procedure StorePasswordCBoxClick(Sender: TObject);

    procedure DisableEnableConnectionPages(Enable: Boolean);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ConnsTreeViewChange(Sender: TObject; Node: TTreeNode); virtual;
    procedure ApplicationFontBtnClick(Sender: TObject);
    procedure DataFontBtnClick(Sender: TObject);
    procedure CodeFontBtnClick(Sender: TObject);
    procedure RemoveWarningFromIgnoreListBtnClick(Sender: TObject);
    procedure ConnsTreeViewDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
    procedure ConnsTreeViewDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure CloneConnectionButtonClick(Sender: TObject);
  private
    FStoredConnections: TMYX_USER_CONNECTIONS;
    FDirty: Boolean;
    FInitControls: Boolean;
    FDiscardingChanges: Boolean;
    FOptionImages: TList;
    FApplicationOptionsForm: TApplicationOptionsForm;
    FCodeFontCharset: TFontCharset;
    FSSHRow: TSSHTunnelRow;   // revival: "Use SSH tunnel" on Connection Parameters (ADR-0048)
    FTestConnectionBtn: TButton;   // revival: "Test" below the Notes label (ADR-0051)
    FGroupMenu: TPopupMenu;        // revival: New / Rename / Delete Group on the connection tree (ADR-0051)
    FNewGroupMI, FRenameGroupMI, FDeleteGroupMI: TMenuItem;
    procedure SSHRowChange(Sender: TObject);
    procedure TestConnectionBtnClick(Sender: TObject);
    // revival: groups of stored connections, kept in storage_path (ADR-0051)
    function IsGroupNode(Node: TTreeNode): Boolean;
    function GroupPathOf(Node: TTreeNode): String;
    function GroupNodeFor(const Path: String): TTreeNode;
    function SelectedGroupNode: TTreeNode;
    procedure UpdateGroupPaths;
    procedure GroupMenuPopup(Sender: TObject);
    procedure NewGroupMIClick(Sender: TObject);
    procedure RenameGroupMIClick(Sender: TObject);
    procedure DeleteGroupMIClick(Sender: TObject);
  protected
    procedure LoadConnectionPage; virtual;
    procedure ApplyConnectionChanges; virtual;
  public
    SelectedConnection: Integer;
  end;

const
  ConnectionsPage = -2;

//----------------------------------------------------------------------------------------------------------------------

implementation

{$R ../forms/OptionsEditor.lfm}

uses
  PNGTools, gnugettext, AppPaths, Math, ModernLook, QtStyle;
  
//----------------------------------------------------------------------------------------------------------------------

constructor TOptionsForm.Create(AOwner: TComponent; ApplOptionForm: TApplicationOptionsForm);

begin
  inherited Create(AOwner);

  Self.FApplicationOptionsForm := ApplOptionForm;
end;

//----------------------------------------------------------------------------------------------------------------------

destructor TOptionsForm.Destroy;

begin
  FApplicationOptionsForm.Free;

  inherited Destroy;
end;

//----------------------------------------------------------------------------------------------------------------------

// Port: the texts of the pixel layout that do not fit, as translated or in the font of this port
procedure TOptionsForm.FitCaptions;

var
  Limit, Right: Integer;

begin
  // General: the captions left of the font lists and of the ignore list
  MakeRoomForLabels([Label2, TntLabel1, TntLabel2, TntLabel6],
    [DefaultFontLU, DataFontLU, CodeFontLU, IgnoreWarningsList]);
  // General: the note below the language list needs three lines, so it takes the room right of the check boxes
  Right := LanguageCBox.Left + LanguageCBox.Width;
  Label4.AutoSize := False;
  Label4.WordWrap := True;
  Label4.SetBounds(Right - 290, LanguageCBox.Top + LanguageCBox.Height + 1, 290, 50);
  StoreWindowsPosCBox.Width := Label4.Left - StoreWindowsPosCBox.Left - 4;
  ShowTipOfDayCBox.Width := StoreWindowsPosCBox.Width;
  DisableTransparencyEffectsCBox.Width := StoreWindowsPosCBox.Width;
  // Editors: the naming patterns, then room between their lists and the captions of the right column
  MakeRoomForLabels([Label6, Label7, Label8], [EdTblPKAutoNamingEd, EdTblIndexNamingEd, EdTblFKNamingEd]);
  EdTblFKNamingEd.Width := DefaultDatatypeComboBox.Width;   // nothing stands to its right
  Limit := Min(Label9.Left, Label10.Left) - 4;
  if EdTblPKAutoNamingEd.Left + EdTblPKAutoNamingEd.Width > Limit then
  begin
    EdTblPKAutoNamingEd.Width := Limit - EdTblPKAutoNamingEd.Left;
    EdTblIndexNamingEd.Width := Limit - EdTblIndexNamingEd.Left;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.OptionsShow(Sender: TObject);

begin
  // Port: ShowModal creates the Qt widgets anew, so what is set on them belongs here. Without the first call the outer
  // page control's tab size rule hides the tabs of the connection pages (see unit QtStyle).
  ScopeTabSizeStyleSheets(Self);

  if not ModernDialogs then
    Exit;

  FlattenPages(OptionPageControl);
  FlattenPages(ConnectionPageControl);
  FlattenGroupBoxes(Self);
  if FApplicationOptionsForm <> nil then
    FlattenGroupBoxes(FApplicationOptionsForm);   // the Browser page
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.FormCreate(Sender: TObject);

begin
  FInitControls := True;
  try
    InitForm(Self);
    // The original's form puts the type list 2 pixels lower than the port field; widgetsets draw it visibly off the line
    TypeCBox.Top := PortEd.Top;
    FitCaptions;

    if (not (MYXCommonOptions.RestoreWindowPos(Self, False))) then
      Position := poMainFormCenter;

    FStoredConnections := nil;
    FDirty := False;
    SelectedConnection := -1;

    OptionPageControl.ActivePageIndex := 0;
    ConnectionPageControl.ActivePageIndex := 0;

    // revival: the SSH tunnel row between Schema and Notes; Notes moves down by one row and its field gives up as
    // much (ADR-0048)
    FSSHRow := TSSHTunnelRow.Create(ConnGeneralTabSheet, ConnectionLbl.Left, SchemataEd.Top + 33,
      SchemataEd.Left + SchemataEd.Width - ConnectionLbl.Left);
    FSSHRow.OnChange := SSHRowChange;
    Label1.Top := Label1.Top + 32;
    ConnMemo.Top := ConnMemo.Top + 32;
    ConnMemo.Height := ConnMemo.Height - 32;

    // revival: "Test" in the free left column below the Notes label (ADR-0051)
    FTestConnectionBtn := TButton.Create(Self);
    FTestConnectionBtn.Parent := ConnGeneralTabSheet;
    FTestConnectionBtn.SetBounds(ConnectionLbl.Left, Label1.Top + Label1.Height + 8,
      ConnMemo.Left - ConnectionLbl.Left - 8, 25);
    FTestConnectionBtn.Caption := _('Test');
    FTestConnectionBtn.Hint := _('Connect with the values shown here, to check them');
    FTestConnectionBtn.ShowHint := True;
    FTestConnectionBtn.OnClick := TestConnectionBtnClick;

    // revival: the context menu for groups of connections (ADR-0051)
    FGroupMenu := TPopupMenu.Create(Self);
    FGroupMenu.OnPopup := GroupMenuPopup;
    FNewGroupMI := TMenuItem.Create(FGroupMenu);
    FNewGroupMI.Caption := _('New Group...');
    FNewGroupMI.OnClick := NewGroupMIClick;
    FGroupMenu.Items.Add(FNewGroupMI);
    FRenameGroupMI := TMenuItem.Create(FGroupMenu);
    FRenameGroupMI.Caption := _('Rename Group...');
    FRenameGroupMI.OnClick := RenameGroupMIClick;
    FGroupMenu.Items.Add(FRenameGroupMI);
    FDeleteGroupMI := TMenuItem.Create(FGroupMenu);
    FDeleteGroupMI.Caption := _('Delete Group');
    FDeleteGroupMI.OnClick := DeleteGroupMIClick;
    FGroupMenu.Items.Add(FDeleteGroupMI);
    ConnsTreeView.PopupMenu := FGroupMenu;
    ConnsTreeView.RightClickSelect := True;

    OptionPageControl.Top := 20;
    OptionPageControl.Height := OptionPageControl.Height - 16;
    HeaderPnl.BringToFront;
    {$IFNDEF LCLWIN32}
    HidePageControlTabs(Self, OptionPageControl);   // Port: the pages would start above the 16 pixels HeaderPnl covers
    {$ENDIF}

    Height := Height - 16;

    PasswordEd.PasswordChar := '*';

    BuildOptionSideBar;

    ShowOptionPage(0);

    DisableEnableConnectionPages(False);

    OnShow := OptionsShow;

    // Port: prototype, see unit ModernLook
    if ModernDialogs then
    begin
      FlattenHeader(HeaderPnl, TitleLbl, [HeaderImg, HeaderBGShape]);
      SidebarScrollBox.BorderStyle := bsNone;
      Panel1.Visible := False;
    end;
  finally
    FInitControls := False;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.FormDestroy(Sender: TObject);
var
  i: Integer;
begin
  FreeAndNil(FSSHRow);
  MYXCommonOptions.AddWindowPos(Self);

  for i := 0 to FOptionImages.Count - 1 do
    TPNGObject(FOptionImages[i]).Free;

  FOptionImages.Free;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.FormClose(Sender: TObject; var Action: TCloseAction);

begin
  if (not (DiscardChanges)) then
    Abort;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.ShowOptionPage(PageNr: Integer);

var
  i: Integer;

begin
  if (not (DiscardChanges)) then
    Exit;

  if (PageNr < 0) then
    PageNr := OptionPageControl.PageCount + PageNr;

  OptionPageControl.ActivePageIndex := PageNr;
  TitleLbl.Caption := OptionPageControl.ActivePage.Caption;

  for i := 0 to SidebarScrollBox.ComponentCount - 1 do
    if (TComponent(SidebarScrollBox.Components[i]) is TTntLabel) then
    begin
      if (TComponent(SidebarScrollBox.Components[i]).Tag = PageNr) then
      begin
        if ModernDialogs then
          TTntLabel(SidebarScrollBox.Components[i]).Color := $00F6EBDC   // Port: prototype, see unit ModernLook
        else
          TTntLabel(SidebarScrollBox.Components[i]).Color := $009F9F9F;
        TTntLabel(SidebarScrollBox.Components[i]).Transparent := False;
      end
      else
      begin
        TTntLabel(SidebarScrollBox.Components[i]).Transparent := True;
      end;
    end;

  OptionPageControlChange(Self);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.OptionImgClick(Sender: TObject);

begin
  ShowOptionPage(TComponent(Sender).Tag);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.AddOptionPage(IconName: WideString; TopPos: Integer; PageNr: Integer; PageTitle: WideString);

var
  Img: TTntImage;
  Lbl: TTntLabel;
  PNGImg: TPNGObject;

begin
  Img := TTntImage.Create(SidebarScrollBox);
  Img.Parent := SidebarScrollBox;
  Img.Width := 48;
  Img.Height := 48;
  Img.Left := (SidebarScrollBox.Width - Img.Width - 2) div 2;
  Img.Top := TopPos;
  PNGImg := LoadPNGImageFromResource(IconName, Img);
  FOptionImages.Add(PNGImg);
  Img.Tag := PageNr;
  Img.OnClick := OptionImgClick;

  Lbl := TTntLabel.Create(SidebarScrollBox);
  Lbl.Parent := SidebarScrollBox;
  Lbl.Caption := ' ' + PageTitle + ' ';
  SizeLabelToCaption(Lbl);
  Lbl.Left := (SidebarScrollBox.Width - Lbl.Width - 2) div 2;
  ;
  Lbl.Top := TopPos + 48 + 4;
  Lbl.Alignment := taCenter;
  Lbl.AutoSize := False;
  Lbl.Tag := PageNr;
  Lbl.Transparent := True;
  Lbl.OnClick := OptionImgClick;
  // Port: a title wider than the side bar ("Allgemeine Einstellungen") takes a second line
  if Lbl.Width > SidebarScrollBox.Width - 4 then
  begin
    Lbl.Caption := PageTitle;
    Lbl.WordWrap := True;
    Lbl.SetBounds(1, Lbl.Top, SidebarScrollBox.Width - 4, 2 * Lbl.Height);
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.BuildOptionSideBar;

var 
  ypos, i: Integer;
  TabSheet: TTabSheet;
  ApplPagesCount: Integer;

begin
  FOptionImages := TList.Create;

  //Start at 25
  ypos := 25;
  ApplPagesCount := 0;
  if (FApplicationOptionsForm <> nil) then
  begin
    FApplicationOptionsForm.DoPageContentChanged := DoPageContentChanged;

    if (FApplicationOptionsForm.DockOptionPageControl <> nil) then
    begin
      ApplPagesCount := FApplicationOptionsForm.DockOptionPageControl.PageCount;

      for i := 0 to ApplPagesCount - 1 do
      begin
        TabSheet := FApplicationOptionsForm.DockOptionPageControl.Pages[0];
        TabSheet.PageControl := OptionPageControl;
        TabSheet.PageIndex := i;
        {$IFNDEF LCLWIN32}
        // Port: leaving its old notebook made the LCL set TabVisible to False, so GTK2 never gets the page
        // (Win32 shows it as a child window anyway; the tabs are hidden behind HeaderPnl on both).
        TabSheet.TabVisible := True;
        {$ENDIF}

        if (i < FApplicationOptionsForm.OptionsImgNames.Count) then
          AddOptionPage(FApplicationOptionsForm.OptionsImgNames[i],
            ypos, i, TabSheet.Caption);

        ypos := ypos + 84;
      end;
      {$IFNDEF LCLWIN32}
      // Port: the moved page now has the index the active page had before, so ShowOptionPage(0) would not
      // switch and GTK2 keeps showing nothing. Select another page first.
      if ApplPagesCount > 0 then
        OptionPageControl.ActivePage := GeneralTabSheet;
      {$ENDIF}
    end;
  end;

  AddOptionPage('options_general', ypos, ApplPagesCount, _('General Options'));

  ypos := ypos + 84;
  AddOptionPage('options_connections', ypos, ApplPagesCount + 1, _('Connections'));

  ypos := ypos + 84;
  AddOptionPage('options_editors', ypos, ApplPagesCount + 2, _('Editors'));
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.DisableEnableConnectionPages(Enable: Boolean);

var
  i: Integer;

begin
  // Enable/Disable Controls on pages
  for i := 0 to ConnectionPageControl.PageCount - 1 do
    DisableEnableControls(ConnectionPageControl.Pages[i], Enable);
  if FSSHRow <> nil then
    FSSHRow.SetEnabled(Enable);   // the summary is grey while the box is unchecked
end;

//----------------------------------------------------------------------------------------------------------------------

// revival: groups of stored connections (ADR-0051). A group is a folder below "Connections"; a connection's group is
// the path of folder names above it, kept in its storage_path ("Customers/ACME"). The tree is the truth while the
// dialog is open: UpdateGroupPaths writes the paths back after every change.

function TOptionsForm.IsGroupNode(Node: TTreeNode): Boolean;

begin
  Result := (Node <> nil) and (Node.Data = nil);
end;

function TOptionsForm.GroupPathOf(Node: TTreeNode): String;

begin
  Result := '';
  if (Node <> nil) and not IsGroupNode(Node) then
    Node := Node.Parent;
  while (Node <> nil) and (Node.Parent <> nil) do
  begin
    if Result = '' then
      Result := Node.Text
    else
      Result := Node.Text + '/' + Result;
    Node := Node.Parent;
  end;
end;

// the folder of a group path below "Connections", made when missing; an empty path is "Connections" itself
function TOptionsForm.GroupNodeFor(const Path: String): TTreeNode;

var
  Rest, Name: String;
  P: Integer;
  Child: TTreeNode;

begin
  Result := ConnsTreeView.Items.GetFirstNode;
  Rest := Path;
  while Rest <> '' do
  begin
    P := Pos('/', Rest);
    if P = 0 then
      P := Length(Rest) + 1;
    Name := Trim(Copy(Rest, 1, P - 1));
    Delete(Rest, 1, P);
    if Name = '' then
      Continue;
    Child := Result.GetFirstChild;
    while (Child <> nil) and not (IsGroupNode(Child) and (Child.Text = Name)) do
      Child := Child.GetNextSibling;
    if Child = nil then
      Child := AddTreeViewChildNode(ConnsTreeView, TTntTreeNode(Result), Name, 5, nil);
    Result := Child;
  end;
end;

// where a new connection or group goes: the selected group, the group of the selected stored connection, else
// "Connections"
function TOptionsForm.SelectedGroupNode: TTreeNode;

var
  Root: TTreeNode;

begin
  Result := ConnsTreeView.Selected;
  if Result = nil then
    Exit(ConnsTreeView.Items.GetFirstNode);
  if not IsGroupNode(Result) then
    Result := Result.Parent;
  Root := Result;
  while Root.Parent <> nil do
    Root := Root.Parent;
  if Root <> ConnsTreeView.Items.GetFirstNode then
    Result := ConnsTreeView.Items.GetFirstNode;
end;

procedure TOptionsForm.UpdateGroupPaths;

var
  Node, Root: TTreeNode;

begin
  Node := ConnsTreeView.Items.GetFirstNode;
  while Node <> nil do
  begin
    if not IsGroupNode(Node) then
    begin
      Root := Node;
      while Root.Parent <> nil do
        Root := Root.Parent;
      if Root = ConnsTreeView.Items.GetFirstNode then
        TMYX_USER_CONNECTION(Node.Data).storage_path := GroupPathOf(Node)
      else
        TMYX_USER_CONNECTION(Node.Data).storage_path := '';
    end;
    Node := Node.GetNext;
  end;
end;

procedure TOptionsForm.GroupMenuPopup(Sender: TObject);

var
  Node: TTreeNode;

begin
  Node := ConnsTreeView.Selected;
  // a new group goes into the selected group or "Connections" (SelectedGroupNode)
  FNewGroupMI.Enabled := FStoredConnections <> nil;
  // groups, not the two folders of the original
  FRenameGroupMI.Enabled := IsGroupNode(Node) and (Node.Parent <> nil);
  FDeleteGroupMI.Enabled := FRenameGroupMI.Enabled;
end;

function ValidGroupName(const Name: String): Boolean;

begin
  Result := (Trim(Name) <> '') and (Pos('/', Name) = 0);
end;

procedure TOptionsForm.NewGroupMIClick(Sender: TObject);

var
  Name: String;
  Parent, Node: TTreeNode;

begin
  Name := '';
  if not InputQuery(_('New Group'), _('Name of the group:'), Name) then
    Exit;
  if not ValidGroupName(Name) then
  begin
    ShowModalDialog(_('New Group'), _('A group needs a name without "/".'), myx_mtError, _('OK'));
    Exit;
  end;
  Parent := SelectedGroupNode;
  Node := AddTreeViewChildNode(ConnsTreeView, TTntTreeNode(Parent), Trim(Name), 5, nil);
  Parent.Expand(False);
  ConnsTreeView.Selected := Node;
end;

procedure TOptionsForm.RenameGroupMIClick(Sender: TObject);

var
  Name: String;
  Node: TTreeNode;

begin
  Node := ConnsTreeView.Selected;
  Name := Node.Text;
  if not InputQuery(_('Rename Group'), _('Name of the group:'), Name) or (Trim(Name) = Node.Text) then
    Exit;
  if not ValidGroupName(Name) then
  begin
    ShowModalDialog(_('Rename Group'), _('A group needs a name without "/".'), myx_mtError, _('OK'));
    Exit;
  end;
  Node.Text := Trim(Name);
  UpdateGroupPaths;
  DoPageContentChanged(Self);
end;

// the group's connections and groups move to the group above it; nothing is deleted
procedure TOptionsForm.DeleteGroupMIClick(Sender: TObject);

var
  Node, Parent: TTreeNode;

begin
  Node := ConnsTreeView.Selected;
  Parent := Node.Parent;
  while Node.GetFirstChild <> nil do
    Node.GetFirstChild.MoveTo(Parent, naAddChild);
  ConnsTreeView.Selected := Parent;
  Node.Delete;
  UpdateGroupPaths;
  DoPageContentChanged(Self);
end;

//----------------------------------------------------------------------------------------------------------------------

// revival: tests the values in the form, applied or not, in a thread; the tunnel's questions arrive through
// Synchronize while the loop below waits (ADR-0051)
procedure TOptionsForm.TestConnectionBtnClick(Sender: TObject);

var
  Conn: TMYX_USER_CONNECTION;
  Test: TConnectionTestThread;
  Password: String;

begin
  Conn := TMYX_USER_CONNECTION.Create(ConnectionEd.Text, UsernameEd.Text, PasswordEd.Text, HostnameEd.Text,
    StrToIntDef(PortEd.Text, 3306), SchemataEd.Text, '', '', MYX_MYSQL_CONN, MYX_FAVORITE_USER_CONNECTION);
  try
    Conn.advanced_options.Assign(ConnValueListEditor.Strings);
    FSSHRow.Save(Conn.advanced_options);
    if Conn.password = '' then
    begin
      // not stored: asked for this test only (an empty answer tests without a password)
      Password := '';
      if not InputQuery(_('Test Connection'), Format(_('Password for %s@%s:'), [Conn.username, Conn.hostname]),
        True, Password) then
        Exit;
      Conn.password := Password;
    end;
    FTestConnectionBtn.Enabled := False;
    Screen.Cursor := crHourGlass;
    Test := TConnectionTestThread.Create(Conn);
    try
      while not Test.Finished do
      begin
        Application.ProcessMessages;
        CheckSynchronize(20);
      end;
      Test.WaitFor;
      Screen.Cursor := crDefault;
      if Test.Outcome.OK then
        ShowModalDialog(_('Test Connection'), Test.Outcome.Text, myx_mtInformation, _('OK'))
      else
        ShowModalDialog(_('Test Connection'), Test.Outcome.Text, myx_mtError, _('OK'));
    finally
      Test.Free;
      Screen.Cursor := crDefault;
      FTestConnectionBtn.Enabled := True;
    end;
  finally
    Conn.Free;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

// revival: the row changed; the Advanced Parameters tab shows the same entries (ADR-0048)
procedure TOptionsForm.SSHRowChange(Sender: TObject);

begin
  FSSHRow.Save(ConnValueListEditor.Strings);
  DoPageContentChanged(Sender);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.CloneConnectionButtonClick(Sender: TObject);

begin
  AddConnection(TMYX_USER_CONNECTION(ConnsTreeView.Selected.Data));
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.CloseBtnClick(Sender: TObject);

begin
  ModalResult := mrOK;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.OptionTreeViewChange(Sender: TObject; Node: TTreeNode);

begin
  if (Node <> nil) then
    if (Node.Data <> nil) then
      if (TObject(Node.Data) is TTabSheet) then
      begin
        OptionPageControl.ActivePage := Node.Data;
        TitleLbl.Caption := Node.Text;

        OptionPageControlChange(Self);
      end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.OptionPageControlChange(Sender: TObject);

begin
  LoadPageData(OptionPageControl.ActivePageIndex);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.ConnsTreeViewChange(Sender: TObject; Node: TTreeNode);

begin
  DeleteConnectionButton.Enabled := False;

  if Assigned(Node) then
    if Assigned(Node.Data) then
    begin
      FInitControls := True;
      try
        ConnectionEd.Text := TMYX_USER_CONNECTION(Node.Data).connection_name;
        UsernameEd.Text := TMYX_USER_CONNECTION(Node.Data).username;
        PasswordEd.Text := TMYX_USER_CONNECTION(Node.Data).password;
        HostnameEd.Text := TMYX_USER_CONNECTION(Node.Data).hostname;
        PortEd.Text := IntToStr(TMYX_USER_CONNECTION(Node.Data).port);
        TypeCBox.ItemIndex := Ord(TMYX_USER_CONNECTION(Node.Data).connection_type);
        SchemataEd.Text := TMYX_USER_CONNECTION(Node.Data).schema;
        ConnMemo.Text := TMYX_USER_CONNECTION(Node.Data).notes;

        ConnValueListEditor.Strings.Assign(TMYX_USER_CONNECTION(Node.Data).advanced_options);
        FSSHRow.Load(TMYX_USER_CONNECTION(Node.Data).advanced_options);   // revival: ADR-0048

        // Enable Controls on pages.
        DisableEnableConnectionPages(True);
      finally
        FInitControls := False;
      end;

      //Set last_connection
      SelectedConnection := FStoredConnections.user_connections.IndexOf(TMYX_USER_CONNECTION(Node.Data));

      if (Visible) and (ConnectionEd.Enabled) and
        (ConnectionPageControl.ActivePage = ConnGeneralTabSheet) then
        ConnectionEd.SetFocus;

      DeleteConnectionButton.Enabled := True;
      CloneConnectionButton.Enabled := True;
    end
    else
    begin
      FInitControls := True;
      try
        ConnectionEd.Text := '';
        UsernameEd.Text := '';
        PasswordEd.Text := '';
        HostnameEd.Text := '';
        PortEd.Text := '';
        TypeCBox.ItemIndex := -1;
        SchemataEd.Text := '';
        ConnMemo.Text := '';

        ConnValueListEditor.Strings.Clear;
        FSSHRow.Clear;   // revival: ADR-0048

        // Disable controls on pages
        DisableEnableConnectionPages(False);
        CloneConnectionButton.Enabled := False;
      finally
        FInitControls := False;
      end;
    end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.DoPageContentChanged(Sender: TObject);

begin
  if not FInitControls then
  begin
    FDirty := True;
    ApplyChangesBtn.Enabled := True;
    DiscardChangesBtn.Enabled := True;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

function TOptionsForm.DiscardChanges(ConfirmDiscard: Boolean): Boolean;

var
  res: Integer;

begin
  DiscardChanges := True;

  //Set DiscardingChanges so there will be no recursive calls
  FDiscardingChanges := True;
  try
    if (FDirty) then
    begin
      if (ConfirmDiscard) then
      begin
        res := ShowModalDialog(_('Save changes?'),
          _('Some of the settings have changed. Do you want to apply these changes permanently?'), myx_mtConfirmation,
          _('Yes') + #13#10 + _('No') + #13#10 + _('Cancel'));

        if (res = 1) then
          ApplyChanges
        else
          if (res = 3) then
          begin
            DiscardChanges := False;
            Exit;
          end;
      end;

      if OptionPageControl.ActivePage = ConnectionsTabSheet then
      begin
        // Reset connection edits.
        ConnsTreeViewChange(Self, ConnsTreeView.Selected);
      end
      else
        LoadPageData(OptionPageControl.ActivePageIndex);

      FDirty := False;
      ApplyChangesBtn.Enabled := False;
      DiscardChangesBtn.Enabled := False;
    end;
  finally
    FDiscardingChanges := False;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.OptionTreeViewChanging(Sender: TObject; Node: TTreeNode; var AllowChange: Boolean);

begin
  DiscardChanges;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.ApplyChangesBtnClick(Sender: TObject);

begin
  ApplyChanges;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.DiscardChangesBtnClick(Sender: TObject);

begin
  DiscardChanges(False);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.ConnsTreeViewChanging(Sender: TObject; Node: TTreeNode; var AllowChange: Boolean);

begin
  if (not (FDiscardingChanges)) then
    AllowChange := DiscardChanges
  else
    AllowChange := True;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.ConnsTreeViewDragDrop(Sender, Source: TObject; X, Y: Integer);

var
  Connection: TMYX_USER_CONNECTION;
  Target,
  Group: TTreeNode;

begin
  // Since we checked it in drag over we can safely assume the sender is the connections treeview.

  // Port: the original only reordered (and used the drop target's index within its group as index into the
  // list of all connections); a connection could not be dropped on a group node and kept its storage type,
  // so a history entry dropped among the stored connections went back to the history on the next load. The
  // drop target may now be a group node (the connection is appended to it), and the storage type follows
  // the group.
  // revival: groups of connections are folders too; the root folder decides the storage type, the folders below it
  // the connection's group (ADR-0051)
  Target := ConnsTreeview.DropTarget;
  Group := Target;
  while Group.Parent <> nil do
    Group := Group.Parent;

  // First move the node in our storage...
  Connection := TMYX_USER_CONNECTION(ConnsTreeview.Selected.Data);
  FStoredConnections.user_connections.Extract(Connection);
  if IsGroupNode(Target) then
    FStoredConnections.user_connections.Add(Connection)
  else
    FStoredConnections.user_connections.Insert(
      FStoredConnections.user_connections.IndexOf(TMYX_USER_CONNECTION(Target.Data)), Connection);

  if Group.Index = 0 then
  begin
    if Connection.storage_type <> MYX_FAVORITE_USER_CONNECTION then
    begin
      Connection.storage_type := MYX_FAVORITE_USER_CONNECTION;
      // Stored connections are listed and chosen by name; history entries usually have none.
      if ConnectionEd.Text = '' then
        ConnectionEd.Text := Connection.username + '@' + Connection.hostname;
      Connection.connection_name := ConnectionEd.Text;
      ConnsTreeView.Selected.Text := ConnectionEd.Text;
    end;
  end
  else
    Connection.storage_type := MYX_HISTORY_USER_CONNECTION;

  // ..then in the treeview.
  if IsGroupNode(Target) then
    ConnsTreeView.Selected.MoveTo(Target, naAddChild)
  else
    ConnsTreeView.Selected.MoveTo(Target, naInsert);
  UpdateGroupPaths;

  DoPageContentChanged(Self);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.ConnsTreeViewDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState;
  var Accept: Boolean);

var
  Node: TTreeNode;

begin
  if Sender <> ConnsTreeView then
    Accept := False
  else
    with ConnsTreeview do
    begin
      Node := DropTarget;
      // Port: group nodes are drop targets too (see ConnsTreeViewDragDrop). Revival: only connections are dragged,
      // not groups, and the History folder has no groups (ADR-0051).
      Accept := Assigned(Selected) and (Selected <> DropTarget) and (Selected.Data <> nil) and Assigned(Node);
    end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.DeleteConnectionButtonClick(Sender: TObject);

var
  pos: Integer;
  Node: TTreeNode;
  
begin
  if (ConnsTreeView.Selected <> nil) and (FStoredConnections <> nil) then
    if (ConnsTreeView.Selected.Data <> nil) then
    begin
      pos := FStoredConnections.user_connections.IndexOf(
        TMYX_USER_CONNECTION(ConnsTreeView.Selected.Data));

      if (pos <> -1) then
      begin
        if (ShowModalDialog(_('Delete connection?'), _('Are you sure you want to delete the connection?') +
          TMYX_USER_CONNECTION(ConnsTreeView.Selected.Data).connection_name + '?',
          myx_mtConfirmation, _('Yes') + #13#10 + _('No')) = 1) then
        begin
          FDirty := False;
          ApplyChangesBtn.Enabled := False;
          DiscardChangesBtn.Enabled := False;

          FStoredConnections.user_connections.Delete(pos);
          Node := ConnsTreeView.Selected;
          ConnsTreeView.Selected := ConnsTreeView.Selected.GetPrev;
          ConnsTreeView.Items.Delete(Node);

          DoPageContentChanged(Self);
        end;
      end;
    end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.AddConnection(UserConn: TMYX_USER_CONNECTION = nil);

// Adds a new connection to the connections treeview. If UserConn is not nil then we have to clone
// this connection and create a copy of it. Otherwise a new connection is created.

var
  Node: TTntTreeNode;
  NewConnection: TMYX_USER_CONNECTION;
  
begin
  if UserConn = nil then
  begin
    NewConnection := TMYX_USER_CONNECTION.Create(_('New Connection'), '', '', '', 3306, '', '', '',
      MYX_MYSQL_CONN, MYX_FAVORITE_USER_CONNECTION);
  end
  else
  begin
    NewConnection := TMYX_USER_CONNECTION.Create(UserConn.get_record_pointer);
    NewConnection.connection_name := _('Copy of ') + NewConnection.connection_name;
  end;

  // revival: into the selected group, a copy into its original's group (ADR-0051)
  if UserConn <> nil then
    Node := AddTreeViewChildNode(ConnsTreeView, GroupNodeFor(UserConn.storage_path), NewConnection.connection_name, 6,
      NewConnection)
  else
    Node := AddTreeViewChildNode(ConnsTreeView, SelectedGroupNode, NewConnection.connection_name, 6, NewConnection);
  FStoredConnections.user_connections.Add(NewConnection);
  UpdateGroupPaths;
  ConnsTreeView.Selected := Node;

  ConnectionEd.SelectAll;

  DoPageContentChanged(Self);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.AddConnectionButtonClick(Sender: TObject);

begin
  AddConnection;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.StorePasswordCBoxClick(Sender: TObject);

begin
  PasswordStorageTypeLbl.Enabled := StorePasswordCBox.Checked;
  PasswordStorageTypeCBox.Enabled := StorePasswordCBox.Checked;

  if (StorePasswordCBox.Checked) then
    PasswordStorageTypeCBox.ItemIndex := 0;

  DoPageContentChanged(Sender);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.LoadConnectionPage;

var
  I: Integer;
  user_conns: PMYX_USER_CONNECTIONS;
  error: MYX_LIB_ERROR;
  FavoritesNode,
  HistoryNode: TTntTreeNode;

begin
  if (FStoredConnections = nil) then
  begin
    ConnsTreeView.Items.Clear;

    //Fetch connections
    user_conns := myx_load_user_connections(
      MYXCommonOptions.UserDataDir + 'mysqlx_user_connections.xml', @error);
    if (error <> MYX_NO_ERROR) then
      raise EMyxError.Create(_('Error while loading stored connections.') + _('Error Number ') + IntToStr(Ord(error)));

    try
    FStoredConnections := TMYX_USER_CONNECTIONS.create(user_conns);
    finally
      myx_free_user_connections(user_conns);
    end;

    FavoritesNode := AddTreeViewChildNode(ConnsTreeView, nil, _('Connections'), 5, nil);
    HistoryNode := AddTreeViewChildNode(ConnsTreeView, nil, _('History'), 5, nil);

    for i := 0 to FStoredConnections.user_connections.Count - 1 do
      if (FStoredConnections.user_connections[i].storage_type =
        MYX_FAVORITE_USER_CONNECTION) then
      begin
        // revival: inside the folders of its group (ADR-0051)
        AddTreeViewChildNode(ConnsTreeView, GroupNodeFor(FStoredConnections.user_connections[i].storage_path),
          FStoredConnections.user_connections[i].connection_name, 6,
          FStoredConnections.user_connections[i]);
      end
      else
      begin
        AddTreeViewChildNode(ConnsTreeView, HistoryNode,
          FStoredConnections.user_connections[i].username + '@' +
          FStoredConnections.user_connections[i].hostname, 6,
          FStoredConnections.user_connections[i]);
      end;

      FavoritesNode.Expand(True);
    end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.LoadPageData(PageNr: Integer);

var
  StrList: TTntStringList;
  FontSize: Single;
  I: Integer;
  Datatype: PMYX_DBM_DATATYPE;

begin
  FInitControls := True;
  try
    if (PageNr = OptionPageControl.PageCount - 3) then
    begin
      ShowTipOfDayCBox.Checked := MYXCommonOptions.ShowTipOfDay;
      StoreWindowsPosCBox.Checked := MYXCommonOptions.StoreWindowsPositions;
      DisableTransparencyEffectsCBox.Checked := MYXCommonOptions.DisableTransparencyEffects;

      LanguageCBox.Items.Text := MYXCommonOptions.AvailableLanguages;

      StrList := TTntStringList.Create;
      try
        StrList.Text := MYXCommonOptions.AvailableLanguageCodes;
        LanguageCBox.ItemIndex := StrList.IndexOf(MYXCommonOptions.Language);
      finally
        StrList.Free;
      end;

      StorePasswordCBox.Checked := not (
        (MYXCommonOptions.PasswordStorageType = MYX_PASSWORD_NOT_STORED));
      StorePasswordCBoxClick(Self);

      PasswordStorageTypeCBox.Items.Text := MYXCommonOptions.AvailablePasswordStorageTypes;
      PasswordStorageTypeCBox.ItemIndex := Ord(MYXCommonOptions.PasswordStorageType) - 2;

      DefaultFontLU.Items.Assign(Screen.Fonts);
      DataFontLU.Items.Assign(Screen.Fonts);
      CodeFontLU.Items.Assign(Screen.Fonts);

      // VCL: Screen.ResetFonts; the LCL builds the font list on demand
      // Port: the LCL caches Screen.Fonts at the first access, which happens before TMainForm.CheckFonts loads
      // the Bitstream Vera Sans Mono files privately, so the family is missing from the list. Without it the
      // code font fell back to "MS Sans Serif" here and was saved that way.
      if FileExists(RuntimeDir + ('fonts' + PathDelim + 'VeraMono.ttf')) and
        (CodeFontLU.Items.IndexOf('Bitstream Vera Sans Mono') = -1) then
        CodeFontLU.Items.Add('Bitstream Vera Sans Mono');

      // Port: the same for the default and data font: "MS Sans Serif" (the default) is not in Screen.Fonts outside
      // Windows, no entry was selected and Apply saved an empty name, which crashed the program at the next
      // start. A name that is not in the list is added so that it is shown and kept.
      if (MYXCommonOptions.DefaultFontName <> '') and
        (DefaultFontLU.Items.IndexOf(MYXCommonOptions.DefaultFontName) = -1) then
        DefaultFontLU.Items.Add(MYXCommonOptions.DefaultFontName);
      if (MYXCommonOptions.DataFontName <> '') and
        (DataFontLU.Items.IndexOf(MYXCommonOptions.DataFontName) = -1) then
        DataFontLU.Items.Add(MYXCommonOptions.DataFontName);
      // Port: the marked fonts go to the top; a sorted list did not find their entries again
      {$IFDEF LCLQT6}
      DefaultFontLU.Sorted := False;
      DataFontLU.Sorted := False;
      CodeFontLU.Sorted := False;
      {$ENDIF}
      MarkBundledFonts(DefaultFontLU.Items, ['Tahoma']);
      MarkBundledFonts(DataFontLU.Items, ['Tahoma']);
      MarkBundledFonts(CodeFontLU.Items, ['Bitstream Vera Sans Mono']);

      DefaultFontLU.ItemIndex := DefaultFontLU.Items.IndexOf(
        FontListName(UIFontName(MYXCommonOptions.DefaultFontName)));
      if (DefaultFontLU.ItemIndex = -1) then
        DefaultFontLU.ItemIndex := DefaultFontLU.Items.IndexOf(FontListName(UIFontName('MS Sans Serif')));

      // The font dialog only allows to pick fonts based on their font size, but we have its height here.
      // So we have to convert from height to size (assuming MM_TEXT as current DC mapping).
      FontSize := -MYXCommonOptions.DefaultFontHeight * 72 / GetDeviceCaps(Canvas.Handle, LOGPIXELSY);
      DefaultFontSizeLU.Text := FloatToStrF(FontSize, ffGeneral, 1, 3);

      DataFontLU.ItemIndex := DataFontLU.Items.IndexOf(
        FontListName(UIFontName(MYXCommonOptions.DataFontName)));
      if (DataFontLU.ItemIndex = -1) then
        DataFontLU.ItemIndex := DataFontLU.Items.IndexOf(FontListName(UIFontName('MS Sans Serif')));

      FontSize := -MYXCommonOptions.DataFontHeight * 72 / GetDeviceCaps(Canvas.Handle, LOGPIXELSY);
      DataFontSizeLU.Text := FloatToStrF(FontSize, ffGeneral, 1, 3);

      CodeFontLU.ItemIndex := CodeFontLU.Items.IndexOf(
        FontListName(UIFontName(MYXCommonOptions.CodeFontName)));
      if (CodeFontLU.ItemIndex = -1) then
        CodeFontLU.ItemIndex := CodeFontLU.Items.IndexOf(FontListName(UIFontName('MS Sans Serif')));

      CodeFontWidthLU.Text := IntToStr(MYXCommonOptions.CodeFontWidth);
      FontSize := -MYXCommonOptions.CodeFontHeight * 72 / GetDeviceCaps(Canvas.Handle, LOGPIXELSY);
      CodeFontSizeLU.Text := FloatToStrF(FontSize, ffGeneral, 1, 3);
      FCodeFontCharset := MYXCommonOptions.CodeFontCharset;

      IgnoreWarningsList.Items.Text := MYXCommonOptions.IgnoreWarningsList.Text;
    end
    else
      if (PageNr = OptionPageControl.PageCount - 2) then
      begin
        LoadConnectionPage;
      end
      else
        if (PageNr = OptionPageControl.PageCount - 1) then
        begin
          KeepRoutineEditorOnTopCBox.Checked := MYXCommonOptions.EditorKeepRoutineEditorOnTop;
          EdTblShowSQLBeforeApplyingCBox.Checked := MYXCommonOptions.EditorTableShowSQLBeforeApplying;
          EdTblAllColsNotNullCBox.Checked := MYXCommonOptions.EditorTableAllColumnsNotNullPerDef;
          EdTblAllIntUnsignedCBox.Checked := MYXCommonOptions.EditorTableIntegerUnsignedPerDef;

          DefaultStorageEngineLU.ItemIndex := DefaultStorageEngineLU.Items.IndexOf(MYXCommonOptions.EditorTableDefaultStorageEngine);

          EdTblPKAutoNamingEd.Text := MYXCommonOptions.EditorTablePKAutoNaming;
          EdTblIndexNamingEd.Text := MYXCommonOptions.EditorTableIndexAutoNaming;
          EdTblFKNamingEd.Text := MYXCommonOptions.EditorTableFKAutoNaming;

          EdTblPKDatatypeEd.Text := MYXCommonOptions.EditorTablePKDataType;
          DefaultDatatypeComboBox.Clear;

          with MYXCommonOptions do
          begin
            for I := 0 to MYXCommonOptions.Datatypes.datatypes_num - 1 do
            begin
              Datatype := PMYX_DBM_DATATYPE(PtrUInt(Datatypes.datatypes) + SizeOf(MYX_DBM_DATATYPE) * I);
              DefaultDatatypeComboBox.Items.Add(Datatype.name);
            end;
          end;

          DefaultDatatypeComboBox.Text := MYXCommonOptions.EditorTableDefColumnDataType;
        end
        else
          if (FApplicationOptionsForm <> nil) then
            FApplicationOptionsForm.SetControls(PageNr);
  finally
    FInitControls := False;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.ApplyConnectionChanges;

begin
  if (ConnsTreeView.Selected <> nil) then
    if (ConnsTreeView.Selected.Data <> nil) then
    begin
      with TMYX_USER_CONNECTION(ConnsTreeView.Selected.Data) do
      begin
        connection_name := ConnectionEd.Text;
        username := UsernameEd.Text;
        password := PasswordEd.Text;
        hostname := HostnameEd.Text;
        port := StrToIntDef(PortEd.Text, 3306);
        connection_type := MYX_USER_CONNECTION_TYPE(TypeCBox.ItemIndex);
        schema := SchemataEd.Text;
        notes := ConnMemo.Text;

        advanced_options.Assign(ConnValueListEditor.Strings);
        FSSHRow.Save(advanced_options);   // revival: the row's SSH settings win (ADR-0048)
      end;

      ConnsTreeView.Selected.Text := ConnectionEd.Text;
    end;

  myx_store_user_connections(FStoredConnections.get_record_pointer, MYXCommonOptions.PasswordStorageType,
    MYXCommonOptions.UserDataDir + 'mysqlx_user_connections.xml');
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.ApplyChanges;

var
  StrList: TTntStringList;
  FontSize: Single;

begin
  if (OptionPageControl.ActivePage = GeneralTabSheet) then
  begin
    MYXCommonOptions.ShowTipOfDay := ShowTipOfDayCBox.Checked;
    MYXCommonOptions.StoreWindowsPositions := StoreWindowsPosCBox.Checked;
    MYXCommonOptions.DisableTransparencyEffects := DisableTransparencyEffectsCBox.Checked;

    StrList := TTntStringList.Create;
    try
      StrList.Text := MYXCommonOptions.AvailableLanguageCodes;
      if (LanguageCBox.ItemIndex > -1) then
        MYXCommonOptions.Language := StrList[LanguageCBox.ItemIndex];
    finally
      StrList.Free;
    end;

    if (not (StorePasswordCBox.Checked)) then
      MYXCommonOptions.PasswordStorageType := MYX_PASSWORD_NOT_STORED
    else
      MYXCommonOptions.PasswordStorageType := MYX_PASSWORD_STORAGE_TYPE(PasswordStorageTypeCBox.ItemIndex + 2);

    MYXCommonOptions.DefaultFontName := FontNameFromList(DefaultFontLU.Text);

    // The font dialog only allows to pick fonts based on their font size, but we have its height here.
    // So we have to convert from height to size (assuming MM_TEXT as current DC mapping).
    FontSize := Abs(StrToFloatDef(DefaultFontSizeLU.Text, 11));
    MYXCommonOptions.DefaultFontHeight := -Round(FontSize * GetDeviceCaps(Canvas.Handle, LOGPIXELSY) / 72);
    MYXCommonOptionProvider.OptionAsInteger['DefaultFontHeight'] := MYXCommonOptions.DefaultFontHeight;

    MYXCommonOptions.DataFontName := FontNameFromList(DataFontLU.Text);
    FontSize := Abs(StrToFloatDef(DataFontSizeLU.Text, 11));
    MYXCommonOptions.DataFontHeight := -Round(FontSize * GetDeviceCaps(Canvas.Handle, LOGPIXELSY) / 72);
    MYXCommonOptionProvider.OptionAsInteger['DataFontHeight'] := MYXCommonOptions.DataFontHeight;

    MYXCommonOptions.CodeFontName := FontNameFromList(CodeFontLU.Text);
    MYXCommonOptionProvider.OptionAsString['CodeFontName'] := MYXCommonOptions.CodeFontName;

    MYXCommonOptions.CodeFontWidth := StrToIntDef(CodeFontWidthLU.Text, 8);
    MYXCommonOptionProvider.OptionAsInteger['CodeFontWidth'] := MYXCommonOptions.CodeFontWidth;

    FontSize := Abs(StrToFloatDef(CodeFontSizeLU.Text, 11));
    MYXCommonOptions.CodeFontHeight := -Round(FontSize * GetDeviceCaps(Canvas.Handle, LOGPIXELSY) / 72);
    MYXCommonOptionProvider.OptionAsInteger['CodeFontHeight'] := MYXCommonOptions.CodeFontHeight;

    MYXCommonOptions.CodeFontCharset := FCodeFontCharset;
    MYXCommonOptionProvider.OptionAsInteger['CodeFontCharset'] := MYXCommonOptions.CodeFontCharSet;

    MYXCommonOptions.IgnoreWarningsList.Text := IgnoreWarningsList.Items.Text;

    MYXCommonOptions.StoreOptions;
  end
  else
    if (OptionPageControl.ActivePage = ConnectionsTabSheet) then
    begin
      ApplyConnectionChanges;
    end
    else
      if (OptionPageControl.ActivePage = EditorsTabSheet) then
      begin
        MYXCommonOptions.EditorKeepRoutineEditorOnTop := KeepRoutineEditorOnTopCBox.Checked;
        MYXCommonOptions.EditorTableShowSQLBeforeApplying := EdTblShowSQLBeforeApplyingCBox.Checked;
        MYXCommonOptions.EditorTableAllColumnsNotNullPerDef := EdTblAllColsNotNullCBox.Checked;
        MYXCommonOptions.EditorTableIntegerUnsignedPerDef := EdTblAllIntUnsignedCBox.Checked;

        MYXCommonOptions.EditorTableDefaultStorageEngine := DefaultStorageEngineLU.Text;

        MYXCommonOptions.EditorTablePKAutoNaming := EdTblPKAutoNamingEd.Text;
        MYXCommonOptions.EditorTableIndexAutoNaming := EdTblIndexNamingEd.Text;
        MYXCommonOptions.EditorTableFKAutoNaming := EdTblFKNamingEd.Text;

        MYXCommonOptions.EditorTablePKDataType := EdTblPKDatatypeEd.Text;
        MYXCommonOptions.EditorTableDefColumnDataType := Uppercase(DefaultDatatypeComboBox.Text);

        MYXCommonOptions.StoreOptions;
      end
      else
        if (FApplicationOptionsForm <> nil) then
        begin
          FApplicationOptionsForm.ApplyChanges(OptionPageControl.ActivePageIndex);

          MYXCommonOptions.StoreOptions;
        end;

  FDirty := False;
  ApplyChangesBtn.Enabled := False;
  DiscardChangesBtn.Enabled := False;

  MessageToAllForms(WM_OptionsChanged, OptionPageControl.ActivePageIndex, 0);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);

begin
  if (Key = VK_F1) then
    ShowHelp;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.ApplicationFontBtnClick(Sender: TObject);

var
  FontDialog: TFontDialog;
  NewIndex: Integer;

begin
  FontDialog := TFontDialog.Create(nil);
  FontDialog.Options := [fdForceFontExist, fdNoStyleSel];
  try
    FontDialog.Font.Name := FontNameFromList(DefaultFontLU.Text);
    FontDialog.Font.Size := StrToIntDef(DefaultFontSizeLU.Text, 8);
    if FontDialog.Execute then
    begin
      NewIndex := DefaultFontLU.Items.IndexOf(FontListName(UIFontName(FontDialog.Font.Name)));
      if NewIndex > -1 then
      begin
        DefaultFontLU.ItemIndex := NewIndex;
        DefaultFontSizeLU.Text := IntToStr(FontDialog.Font.Size);
        DoPageContentChanged(Self);
      end;
    end;
  finally
    FontDialog.Free;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.DataFontBtnClick(Sender: TObject);

var
  FontDialog: TFontDialog;
  NewIndex: Integer;

begin
  FontDialog := TFontDialog.Create(nil);
  FontDialog.Options := [fdForceFontExist, fdNoStyleSel];
  try
    FontDialog.Font.Name := FontNameFromList(DataFontLU.Text);
    FontDialog.Font.Size := StrToIntDef(DataFontSizeLU.Text, 8);
    if FontDialog.Execute then
    begin
      NewIndex := DataFontLU.Items.IndexOf(FontListName(UIFontName(FontDialog.Font.Name)));
      if NewIndex > -1 then
      begin
        DataFontLU.ItemIndex := NewIndex;
        DataFontSizeLU.Text := IntToStr(FontDialog.Font.Size);
        DoPageContentChanged(Self);
      end;
    end;
  finally
    FontDialog.Free;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.CodeFontBtnClick(Sender: TObject);

var
  FontDialog: TFontDialog;
  NewIndex: Integer;

begin
  FontDialog := TFontDialog.Create(nil);
  FontDialog.Options := [fdForceFontExist, fdNoStyleSel];
  try
    FontDialog.Font.Name := FontNameFromList(CodeFontLU.Text);
    FontDialog.Font.Size := StrToIntDef(CodeFontSizeLU.Text, 8);
    FontDialog.Font.Charset := FCodeFontCharset;
    if (FontDialog.Execute) then
    begin
      NewIndex := CodeFontLU.Items.IndexOf(FontListName(UIFontName(FontDialog.Font.Name)));
      if NewIndex > -1 then
      begin
        CodeFontLU.ItemIndex := NewIndex;
        CodeFontSizeLU.Text := IntToStr(FontDialog.Font.Size);
        CodeFontWidthLU.Text := IntToStr(FontDialog.Font.Size);
        FCodeFontCharset := FontDialog.Font.Charset;
        DoPageContentChanged(Self);
      end;
    end;
  finally
    FontDialog.Free;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TOptionsForm.RemoveWarningFromIgnoreListBtnClick(Sender: TObject);

var
  i: Integer;

begin
  i := 0;
  while (i < IgnoreWarningsList.Items.Count) do
  begin
    if (IgnoreWarningsList.Selected[i]) then
      IgnoreWarningsList.Items.Delete(i)
    else
      inc(i);
  end;

  DoPageContentChanged(Self);
end;

//----------------------------------------------------------------------------------------------------------------------

end.

