unit SchemataTreeView;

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
  LCLType, gnugettext, {$IFDEF LCLWIN32}Windows{$ELSE}{$IFDEF MSWINDOWS}Windows, {$ENDIF}LCLIntf, WinAliases, Types{$ENDIF}, Messages, SysUtils, Variants, Classes, Graphics, SyncObjs,
  Controls, Forms, Dialogs, AdvancedEdit, StdCtrls, ExtCtrls, ComCtrls, Menus,
  MySQLConnection, AuxFuncs, myx_public_interface, MyxError, ImgList,
  EditorTable, laz.VirtualTrees, VTCompat, PNGImage, Contnrs, TntClasses, TntForms, TntSysUtils,
  TntMenus, TntStdCtrls, TntExtCtrls, TntClipBrd, Options, CommonTypes, Unicode,
  myx_util_public_interface;

const
  // Timer constants for delayed actions.
  SearchTimer = 1;
  SearchTimeout  = 500;           // Number of milliseconds after which search starts when there was a keypress.

type
  TSchemaVirtualNode = class;

  TSchemaObjectEvent = procedure(Sender: TObject; CatalogName: WideString; SchemaName: WideString;
    SchemaObj: TObject) of object;

  TSearchTarget = (
    smSchemata,
    smTables,
    smColumns,
    smIndices,
    smStoredProcAndFunc,
    smViews,
    smTriggers
  );
  TSearchTargets = set of TSearchTarget;

  TSchemataFrame = class(TTntFrame, ISchemaInfo)
    TopPnl: TTntPanel;
    SchemataLbl: TTntLabel;
    SpacerPnl: TTntPanel;
    AdvancedEdit: TAdvancedEditFrame;
    SchemaSearchPopupMenu: TTntPopupMenu;
    SchemaTreeViewPopupMenu: TTntPopupMenu;
    SchemataAssetsImageList: TImageList;
    CatalogVST: TVirtualStringTree;
    SearchSchemataMI: TTntMenuItem;
    RefreshCatalogsSchemataListMI: TTntMenuItem;
    CreateNewTableMI: TTntMenuItem;
    CreateNewSchemaMI: TTntMenuItem;
    N2: TTntMenuItem;
    CreateNewViewMI: TTntMenuItem;
    CreateNewStoredProcedureMI: TTntMenuItem;
    N1: TTntMenuItem;
    EditMI: TTntMenuItem;
    DropMI: TTntMenuItem;
    RenameMI: TTntMenuItem;
    SearchAssetsMI: TTntMenuItem;
    SearchColumnsMI: TTntMenuItem;
    SearchAllMI: TTntMenuItem;
    CopyAssetSQLMI: TTntMenuItem;
    CustomMI: TTntMenuItem;
    N3: TTntMenuItem;
    SchemataSubMI: TTntMenuItem;
    TableSubMI: TTntMenuItem;
    ColumnsSubMI: TTntMenuItem;
    SPSubMI: TTntMenuItem;
    ViewsSubMI: TTntMenuItem;
    TriggersSubMI: TTntMenuItem;
    IndicesSubMI: TTntMenuItem;
    procedure AdvancedEditSearchEdChange(Sender: TObject);

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure ReloadSchemaTree;
    procedure FillSchemaTree(searchStr: WideString = ''; ReloadSchemata: Boolean = False);
    procedure RefreshCatalogsSchemataListMIClick(Sender: TObject);
    procedure RebuildSchemaTree(MySQLMajorVersion: Integer; CatalogList: TMYX_CATALOGS;
      Catalog: TMYX_CATALOG; searchStr: WideString);

    procedure GetCatalogList(Sender: TObject);
    procedure RefreshCatalogList(Sender: TObject);

    procedure FetchSchemaTables(Sender: TObject);
    procedure FetchSchemaTablesNoLock(Sender: TObject);
    procedure SchemaTablesFetched(Sender: TObject);
    procedure SchemaTablesFetchedForSearch(Sender: TObject);
    procedure RefreshTableNames(SchemaNode: TSchemaVirtualNode);
    procedure FillTableNamesDirectly(SchemaNode: TSchemaVirtualNode);

    procedure FetchSchemaIndices(Sender: TObject);
    procedure SchemaIndicesFetched(Sender: TObject);
    procedure RefreshIndicesNames(SchemaNode: TSchemaVirtualNode);

    procedure FillSpacerPnl;
    procedure CreateNewSchemaMIClick(Sender: TObject);
    procedure SchemaTreeViewPopupMenuPopup(Sender: TObject);
    procedure CreateNewTableMIClick(Sender: TObject);

    procedure EditTable(Catalog: WideString;
      Schema: WideString; Table: WideString);
    procedure CatalogVSTAfterCellPaint(Sender: TBaseVirtualTree;
      TargetCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex;
      CellRect: TRect);
    procedure CatalogVSTGetText(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
      var CellText: String);
    procedure CatalogVSTGetImageIndex(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Kind: TVTImageKind; Column: TColumnIndex;
      var Ghosted: Boolean; var ImageIndex: Integer);
    procedure CatalogVSTMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure CatalogVSTExpanding(Sender: TBaseVirtualTree;
      Node: PVirtualNode; var Allowed: Boolean);
    procedure CatalogVSTChange(Sender: TBaseVirtualTree;
      Node: PVirtualNode);
    procedure ClearCatalogTree;

    procedure DoTableEditorApplyedChanges(Sender: TObject);

    procedure GetExpandedNodes(NodesList: TTntStringList;
      Tree: TVirtualStringTree; Node: PVirtualNode);
    function ReExpandedNodes(NodesList: TTntStringList; index: Integer;
      Tree: TVirtualStringTree; Node: PVirtualNode): Integer;
    function GetCatalogVSTFocusedObject(MatchClass: TClass = nil): TObject;
    procedure CatalogVSTPaintText(Sender: TBaseVirtualTree;
      const TargetCanvas: TCanvas; Node: PVirtualNode;
      Column: TColumnIndex; TextType: TVSTTextType);
    procedure CatalogVSTCompareNodes(Sender: TBaseVirtualTree; Node1,
      Node2: PVirtualNode; Column: TColumnIndex; var Result: Integer);
    procedure DropMIClick(Sender: TObject);
    procedure EditMIClick(Sender: TObject);
    procedure CreateNewStoredProcedureMIClick(Sender: TObject);
    procedure CreateNewViewMIClick(Sender: TObject);
    procedure RenameMIClick(Sender: TObject);
    procedure SearchMIClick(Sender: TObject);
    procedure CopyAssetSQLMIClick(Sender: TObject);
    function GetAssetSQLCreateText: WideString;
    procedure MenuDrawItem(Sender: TObject; ACanvas: TCanvas; ARect: TRect; State: TOwnerDrawState);
    procedure MenuMeasureItem(Sender: TObject; ACanvas: TCanvas; var Width, Height: Integer);

    procedure SchemaPrivCountCallback(Sender: TObject);

  private
    SchemaPrivCount: Integer;

    LastCatalogName, LastSchemaName: WideString;

    FCreateTable,
    FEditTable,
    FSchemaTreeReloaded: TNotifyEvent;
    FLastVerticalOffset: Integer;

    FCreateView,
    FCreateStoredProcedure,
    FEditView,
    FEditStoredProcedure: TSchemaObjectEvent;

    TreeSpacerImgList: TImageList;

    TreeBtnOpenPNGImg,
    TreeBtnClosedPNGImg: TPNGObject;

    CatalogPNGImg,
    SchemaPNGImg,
    TablePNGImg,
    ColumnPKPNGImg,
    ColumnPNGImg,
    IndexPNGImg,
    UserPNGImg,
    SPPNGImg,
    ViewPNGImg: TPNGObject;

    ExpandedNodesList: TTntStringList;
    ThreadsDisabled: Boolean;

    FPaintDefaultSchemaBold: Boolean;

    FDefaultSchema: WideString;
    FDefaultSchemaNode: TSchemaVirtualNode;
    FMySQLConnection: TMySQLConn;
    FSearchTargets: TSearchTargets;
    FSearchString: WideString;

    // Port: the tree is changed in the main thread only. The original also changed it from the search thread and
    // guarded it with FSearchLock, which made the main thread wait for network work; the fetch threads touched the
    // GUI. Now fetch threads only fill schema objects, and FFetchLock only serializes the fetching itself.
    FFetchLock: TCriticalSection;
    FTreeGeneration: Cardinal;       // Incremented whenever the tree is cleared: nodes kept by fetches are gone.
    FPendingSchemas: TList;          // Schemata whose tables are being fetched in the background.
    FPendingFetches: Integer;        // Fetches (tables and indices) that still write into schema objects.
    FExpandFetches: Integer;         // Table fetches started by expanding a node; the search input waits for them.
    FRetiredObjects: TObjectList;    // Schema objects replaced while fetches were pending, freed after them.
    FCatalogFetching: Boolean;       // A catalog fetch is queued or running.
    FReloadAgain: Boolean;           // The tree was reloaded meanwhile; fetch the catalogs once more afterwards.
    FCatalogError: TObject;          // Exception of the catalog fetch, raised again in the main thread.

    FOptionProvider: IOptionProvider;
    FShowEscapedNames: Boolean;
    FFetchTables: Boolean;

    function QC: WideString;

    procedure WMTimer(var Msg: TWMTimer); message WM_TIMER;
  protected
    procedure DoSearch(Thread: TThread);
    procedure SearchStart(Thread: TThread);
    procedure SearchStep(Thread: TThread);
    procedure SearchFetched(Thread: TThread);
    function NodeIsCurrent(SchemaNode: TSchemaVirtualNode): Boolean;
    function FindTablesNode(Schema: TMYX_SCHEMA): PVirtualNode;
    procedure BeginFetch(SchemaNode: TSchemaVirtualNode);
    procedure EndFetch;
    procedure EndTablesFetch(SchemaNode: TSchemaVirtualNode);
    procedure RetireObject(AObject: TObject);
    function GetOptionProvider: IOptionProvider;
    procedure PrepareSearch(Text: WideString);
    procedure SetShowSchemaAssets(ShowSchemaAssets: Boolean);
    function GetShowSchemaAssets: Boolean;
    procedure LoadOptions;
    procedure SaveOptions;

    procedure SetPopupMenuEditEntries(PopupMenuEditEntries: Boolean);
    function GetPopupMenuEditEntries: Boolean;
    procedure SetDefaultSchema(DefaultSchema: WideString);
    procedure SearchTerminated(Sender: TObject);
    procedure StopSearch;
    procedure FetchSchemaTablesFromNode(FMySQLConnection: TMySQLConn; SchemaNode: TSchemaVirtualNode);
  public
    CatalogList: TMYX_CATALOGS;
    SchemaPatterns: TTntStringList;
    AddedSchemataList: TObjectList;

    CurrentCatalog: TMYX_CATALOG;
    CurrentSchema: TMYX_SCHEMA;
    CurrentSchemaNodes: TList;
    CurrentTable: TMYX_SCHEMA_TABLE;

    //User must not expand SchemaTree manually
    LockSchemaTreeExpansion: Boolean;
    LockSchemaTreeSelection: Boolean;

    EditorTableForm: TEditorTableForm;

    ExpandSchemaOnLaunch: WideString;

    FShowSchemaAssets,
    FShowAssetsOnSchemaExpansion,
    FPopupMenuEditEntries: Boolean;

    SelectTableAfterTablesNodeExpand: WideString;

    procedure GetSelectedTables(List: TWidestringList);
    procedure ResetCatalogDisplay;

    property DefaultSchema: WideString read FDefaultSchema write SetDefaultSchema;
    property FetchTables: Boolean read FFetchTables write FFetchTables;
    property ShowEscapedNames: Boolean read FShowEscapedNames write FShowEscapedNames;
    property MySQLConnection: TMySQLConn read FMySQLConnection write FMySQLConnection;
    property PaintDefaultSchemaBold: Boolean read FPaintDefaultSchemaBold write FPaintDefaultSchemaBold;
    property PopupMenuEditEntries: Boolean read GetPopupMenuEditEntries write SetPopupMenuEditEntries;
    property ShowAssetsOnSchemaExpansion: Boolean read FShowAssetsOnSchemaExpansion write FShowAssetsOnSchemaExpansion;
    property ShowSchemaAssets: Boolean read GetShowSchemaAssets write SetShowSchemaAssets;

    property OnCreateTable: TNotifyEvent read FCreateTable write FCreateTable;
    property OnCreateView: TSchemaObjectEvent read FCreateView write FCreateView;
    property OnCreateStoredProcedure: TSchemaObjectEvent read FCreateStoredProcedure write FCreateStoredProcedure;
    property OnEditTable: TNotifyEvent read FEditTable write FEditTable;
    property OnEditView: TSchemaObjectEvent read FEditView write FEditView;
    property OnEditStoredProcedure: TSchemaObjectEvent read FEditStoredProcedure write FEditStoredProcedure;
    property OnSchemaTreeReloaded: TNotifyEvent read FSchemaTreeReloaded write FSchemaTreeReloaded;
  published
    property SearchTargets: TSearchTargets read FSearchTargets write FSearchTargets;
  end;

  TSchemaSubNodeType = (
    TSNTables,
    TSNIndices,
    TSNViews,
    TSNStoredProcedures,
    TSNEvents,
    TSNDevDocs,
    TSNUsers
  );

  TSchemaSubNode = class(TObject)
    constructor Create(Catalog: TMYX_CATALOG; Schema: TMYX_SCHEMA; SubNodeType: TSchemaSubNodeType);
  private
    FCatalog: TMYX_CATALOG;
    FSchema: TMYX_SCHEMA;
    FSubNodeType: TSchemaSubNodeType;
  published
    property Catalog: TMYX_CATALOG read FCatalog;
    property Schema: TMYX_SCHEMA read FSchema;
    property SubNodeType: TSchemaSubNodeType read FSubNodeType;
  end;

  TSchemaVirtualNode = class(TObject)
    constructor Create(Node: PVirtualNode; Schema: TMYX_SCHEMA);
  private
    FSchema: TMYX_SCHEMA;
    FNode: PVirtualNode;
  public
    // Port: set when the node is handed to a fetch thread. Generation is the tree's generation at that time (the node
    // is gone when the tree has been cleared since), FetchError the exception of the fetch, raised again in the main
    // thread.
    Generation: Cardinal;
    FetchError: TObject;
    property Schema: TMYX_SCHEMA read FSchema write FSchema;
    property Node: PVirtualNode read FNode write FNode;
  end;

//----------------------------------------------------------------------------------------------------------------------

implementation

uses
  TypInfo, PNGTools;
  
{$R ../forms/SchemataTreeView.lfm}

// Port: the original put object names between backticks as they are; a name containing a backtick ended the
// identifier early and the rest of the name became part of the statement.
function QuoteIdentifier(const Name: WideString): WideString;
begin
  Result := '`' + Tnt_WideStringReplace(Name, '`', '``', [rfReplaceAll]) + '`';
end;

// Port: the OnGetText event of the newer VirtualTreeView takes a String variable
procedure CallOnGetText(Tree: TVirtualStringTree; Node: PVirtualNode; var Caption: WideString);

var
  CellText: String;

begin
  CellText := '';
  Tree.OnGetText(TBaseVirtualTree(Tree), Node, 0, ttNormal, CellText);
  Caption := UTF8Decode(CellText);
end;


const
  AllSearchTargets = [smSchemata, smTables, smColumns, smIndices, smStoredProcAndFunc, smViews, smTriggers];

type
  TSearchMethod = procedure(Thread: TThread) of object;

  TSearchThread = class(TThread)
  private
    FMethod: TSearchMethod; // This method is called in the context of the thread.
    FFrame: TSchemataFrame;
  protected
    procedure Execute; override;
  public
    // Port: the state of this search run, used by the frame's synchronized search steps in the main thread. Kept
    // per thread because a terminated search may still be finishing while the next one runs.
    Node: PVirtualNode;          // Node to continue with (Started: after), or nil when the search is finished.
    Started: Boolean;
    Generation: Cardinal;        // Tree generation when the search started.
    Fetch: TSchemaVirtualNode;   // Schema whose tables must be fetched before the search continues.

    constructor Create(Frame: TSchemataFrame; Method: TSearchMethod);
    procedure RunStart;
    procedure RunStep;
    procedure RunFetched;
    procedure RunFinish;

    property Terminated;
  end;

var
  SearchThread: TSearchThread; // This is a singleton. There must be no two search threads at the same time!

//----------------- TSearchThread --------------------------------------------------------------------------------------

constructor TSearchThread.Create(Frame: TSchemataFrame; Method: TSearchMethod);

begin
  inherited Create(True);

  FFrame := Frame;
  FMethod := Method;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSearchThread.RunStart;

begin
  FFrame.SearchStart(Self);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSearchThread.RunStep;

begin
  FFrame.SearchStep(Self);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSearchThread.RunFetched;

begin
  FFrame.SearchFetched(Self);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSearchThread.RunFinish;

begin
  FFrame.CatalogVST.Cursor := crDefault;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSearchThread.Execute;

begin
  if not Terminated then
    FMethod(Self);
end;

//----------------- TSchemaSubNote -------------------------------------------------------------------------------------

constructor TSchemaSubNode.Create(Catalog: TMYX_CATALOG; Schema: TMYX_SCHEMA; SubNodeType: TSchemaSubNodeType);

begin
  FCatalog := Catalog;
  FSchema := Schema;
  FSubNodeType := SubNodeType;
end;

//----------------------------------------------------------------------------------------------------------------------

constructor TSchemaVirtualNode.Create(Node: PVirtualNode; Schema: TMYX_SCHEMA);

begin
  self.Node := Node;
  FSchema := Schema;
end;

//----------------------------------------------------------------------------------------------------------------------

constructor TSchemataFrame.Create(AOwner: TComponent);

begin
  inherited Create(AOwner);

  FMySQLConnection := nil;
  CatalogList := nil;
  FFetchLock := TCriticalSection.Create;
  FPendingSchemas := TList.Create;
  FRetiredObjects := TObjectList.Create;
  SchemaPatterns := TTntStringList.Create;
  AddedSchemataList := TObjectList.Create;
  FShowEscapedNames := False;
  FFetchTables := True;

  ThreadsDisabled := False;

  //Create Lists
  CurrentSchemaNodes := TList.Create;

  //Init variables
  CurrentCatalog := nil; //Catalog;
  CurrentSchema := nil;
  CurrentTable := nil;
  LockSchemaTreeExpansion := True;
  LockSchemaTreeSelection := True;

  FDefaultSchemaNode := TSchemaVirtualNode.Create(nil, nil);
  FDefaultSchema := '';

  FPaintDefaultSchemaBold := False;

  FShowAssetsOnSchemaExpansion := False;
  FShowSchemaAssets := True;
  FPopupMenuEditEntries := True;

  ExpandSchemaOnLaunch := '';
  SelectTableAfterTablesNodeExpand := '';

  ExpandedNodesList := TTntStringList.Create;

  EditorTableForm := nil;
  FCreateTable := nil;
  FEditTable := nil;
  FSchemaTreeReloaded := nil;

  TreeBtnOpenPNGImg := LoadPNGImageFromResource('tree_button_open');
  TreeBtnClosedPNGImg := LoadPNGImageFromResource('tree_button_closed');

  CatalogPNGImg := LoadPNGImageFromResource('catalog_16x16');
  SchemaPNGImg := LoadPNGImageFromResource('schema_16x16');
  TablePNGImg := LoadPNGImageFromResource('asset_table_16x16');
  ColumnPKPNGImg := LoadPNGImageFromResource('column_pk');
  ColumnPNGImg := LoadPNGImageFromResource('column');
  IndexPNGImg := LoadPNGImageFromResource('asset_index_16x16');
  UserPNGImg := LoadPNGImageFromResource('users_16x16');
  SPPNGImg := LoadPNGImageFromResource('asset_sp_16x16');
  ViewPNGImg := LoadPNGImageFromResource('asset_view_16x16');

  TreeSpacerImgList := GetTransparentImgList(10);
  CatalogVST.Images := TreeSpacerImgList;

  CatalogVST.NodeDataSize := Sizeof(Pointer);

  LoadOptions;
end;

//----------------------------------------------------------------------------------------------------------------------

destructor TSchemataFrame.Destroy;

begin
  CurrentSchemaNodes.Free;

  if (EditorTableForm <> nil) then
    EditorTableForm.Free;

  if (CatalogList <> nil) then
    CatalogList.Free;

  FDefaultSchemaNode.Free;

  SchemaPatterns.Free;
  AddedSchemataList.Free;

  TreeSpacerImgList.Free;

  TreeBtnOpenPNGImg.Free;
  TreeBtnClosedPNGImg.Free;

  CatalogPNGImg.Free;
  SchemaPNGImg.Free;
  IndexPNGImg.Free;
  TablePNGImg.Free;
  ColumnPKPNGImg.Free;
  ColumnPNGImg.Free;
  UserPNGImg.Free;
  SPPNGImg.Free;
  ViewPNGImg.Free;

  ExpandedNodesList.Free;
  FPendingSchemas.Free;
  FRetiredObjects.Free;
  FFetchLock.Free;

  inherited Destroy;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.PrepareSearch(Text: WideString);

// Prepares a search run by stopping any pending run, keeping the new search type and string for the search thread and
// starting a timer that is used to collect number of characters before the actual search starts.
// If the search string is empty then no new search run is prepared.

begin
  StopSearch;

  if Length(Text) > 0 then
  begin
    FSearchString := Text;
    SetTimer(Handle, SearchTimer, SearchTimeout, nil);
  end
  else
    // No search is active anymore. Make everything visible again in the treeview.
    ResetCatalogDisplay;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SetShowSchemaAssets(ShowSchemaAssets: Boolean);

begin
  FShowSchemaAssets := ShowSchemaAssets;

  if (not (FShowSchemaAssets) and (not (FShowAssetsOnSchemaExpansion))) then
    CatalogVST.Images := nil
  else
    CatalogVST.Images := TreeSpacerImgList;

  if (FShowSchemaAssets) or (ShowAssetsOnSchemaExpansion) then
    AdvancedEdit.PopupMenu := SchemaSearchPopupMenu
  else
    AdvancedEdit.PopupMenu := nil;

  AdvancedEdit.Invalidate;

  {if (ShowSchemaAssets) then
  begin
    EditMI.Visible := True;
    N1.Visible := True;
  end
  else
  begin
    EditMI.Visible := False;
    N1.Visible := False;
  end;}
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.DoSearch(Thread: TThread);

// Searches through the catalog treeview and hides all nodes whose captions do not fit the search text.

// Port: runs in the search thread as in the original, but the tree is only touched in the main thread (SearchStart,
// SearchStep, SearchFetched); this thread only waits for the tables of a schema to be fetched.

var
  Search: TSearchThread;

begin
  Search := TSearchThread(Thread);
  try
    TThread.Synchronize(Search, Search.RunStart);
    while Assigned(Search.Node) and not Search.Terminated do
    begin
      TThread.Synchronize(Search, Search.RunStep);
      if Assigned(Search.Fetch) then
      try
        FMySQLConnection.FetchData(dkSchemaTables, FetchSchemaTablesNoLock, SchemaTablesFetchedForSearch,
          Search.Fetch, _('Fetching assets ...'), False, True, True, Search);
      finally
        TThread.Synchronize(Search, Search.RunFetched);
      end;
    end;
  finally
    TThread.Synchronize(Search, Search.RunFinish);
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SearchStart(Thread: TThread);

// Port: first part of DoSearch, in the main thread.

var
  Search: TSearchThread;
  Node: PVirtualNode;

begin
  Search := TSearchThread(Thread);
  Search.Node := nil;
  if Search.Terminated then
    Exit;

  CatalogVST.Cursor := crAppStart;

  // First hide all nodes in one rush.
  CatalogVST.BeginUpdate;
  try
    // Use the NoInit methods for walking the tree. This way only already existing nodes are traversed.
    // No need to make nodes visible that aren't loaded yet.
    Node := CatalogVST.GetFirstNoInit;
    while Assigned(Node) do
    begin
      CatalogVST.IsVisible[Node] := False;
      Node := CatalogVST.GetNextNoInit(Node);
    end;
  finally
    CatalogVST.EndUpdate;
  end;

  if FMySQLConnection.MySQL = nil then
    FMySQLConnection.Reconnect;

  Search.Generation := FTreeGeneration;
  Search.Node := CatalogVST.GetFirst;
  Search.Started := False;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SearchStep(Thread: TThread);

// Port: the loop of DoSearch, in the main thread. Runs until a schema's tables must be fetched (Search.Fetch, the
// search thread then fetches them and calls again) or the tree has been searched (Search.Node = nil).

var
  Search: TSearchThread;
  Node: PVirtualNode;
  Text: String;
  NodeData: ^TObject;

begin
  Search := TSearchThread(Thread);
  Search.Fetch := nil;
  // A cleared tree has no more nodes to search; its nodes are gone.
  if Search.Terminated or (Search.Generation <> FTreeGeneration) then
  begin
    Search.Node := nil;
    Exit;
  end;

  // The first step starts with Search.Node, later ones after it (the schema whose tables have been fetched).
  if Search.Started then
    Node := CatalogVST.GetNext(Search.Node)
  else
    Node := Search.Node;
  Search.Started := True;

  // Reshow nodes step by step if they match, giving so a kind of progress when searching.
  while Assigned(Node) do
  begin
    // Check each node type and consider it only if it is allowed to be searched.
    NodeData := CatalogVST.GetNodeData(Node);
    if NodeData^ is TMYX_SCHEMA then
    begin
      // Schema nodes need a bit more work.
      if smSchemata in FSearchTargets then
      begin
        CatalogVSTGetText(CatalogVST, Node, 0, ttNormal, Text);
        CatalogVST.FullyVisible[Node] := myx_match_pattern(Text, FSearchString, 0, 0) <> 0;
      end;

      // Check if the schema node's subdata has been loaded already. Schemata whose tables are being fetched for
      // an expanded node are left out; that fetch fills them.
      if FFetchTables and (TMYX_SCHEMA(NodeData^).schema_tables = nil) and
        (FPendingSchemas.IndexOf(NodeData^) < 0) then
      begin
        Search.Fetch := TSchemaVirtualNode.Create(Node, TMYX_SCHEMA(NodeData^));
        BeginFetch(Search.Fetch);
        FPendingSchemas.Add(NodeData^);
        Search.Node := Node;
        Exit;
      end;
    end
    else
      if NodeData^ <> nil then
      begin
        // All other nodes.
        // TODO: views and triggers must yet be considered for search once they are available.
        if (smTables in FSearchTargets) and (NodeData^ is TMYX_SCHEMA_TABLE) or
          (smColumns in FSearchTargets) and ((NodeData^ is TMYX_TABLE_INDEX_COLUMN) or (NodeData^ is TMYX_SCHEMA_TABLE_COLUMN)) or
          (smIndices in FSearchTargets) and (NodeData^ is TMYX_TABLE_INDEX) or
          (smStoredProcAndFunc in FSearchTargets) and (NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) or
          (smColumns in FSearchTargets) and (NodeData^ is TMYX_SCHEMA_TABLE_COLUMN) then
        begin
          CatalogVSTGetText(CatalogVST, Node, 0, ttNormal, Text);
          CatalogVST.FullyVisible[Node] := myx_match_pattern(Text, FSearchString, 0, 0) <> 0;
        end;
      end;
    Node := CatalogVST.GetNext(Node);
  end;

  Search.Node := nil;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SearchFetched(Thread: TThread);

// Port: the search thread has fetched (or given up fetching) Search.Fetch. Its nodes were filled by
// SchemaTablesFetchedForSearch if the fetch succeeded.

var
  Search: TSearchThread;

begin
  Search := TSearchThread(Thread);
  if Assigned(Search.Fetch) then
  begin
    FPendingSchemas.Remove(Search.Fetch.Schema);
    FreeAndNil(Search.Fetch);
    EndFetch;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

function TSchemataFrame.GetOptionProvider: IOptionProvider;

// Gets an option provider from one of our owners, if there's any.
// Returns nil if none could be found.

var
  Intf: IAdaptable;
  Component: TComponent;

begin
  Result := nil;
  Component := Self;
  while Component.Owner <> nil do
  begin
    if (Component is TCustomForm) and Supports(Component, IAdaptable, Intf) then
    begin
      Result := Intf.GetAdapter(IOptionProvider) as IOptionProvider;
      Break;
    end;

    Component := Component.Owner;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

function TSchemataFrame.GetShowSchemaAssets: Boolean;

begin
  Result := FShowSchemaAssets;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.LoadOptions;

var
  S: string;

begin
  // Read the search options.
  FOptionProvider := GetOptionProvider;
  if Assigned(FOptionProvider) then
  begin
    S := FOptionProvider.OptionAsString['SchemaSearchTargets'];
    if (S='')then
      S := 'smSchemata';

    SetSetProp(Self, GetPropInfo(Self, 'SearchTargets'), S);

    // Adjust menu entries according to the options.
    SchemataSubMI.Checked := smSchemata in FSearchTargets;
    TableSubMI.Checked := smTables in FSearchTargets;
    ColumnsSubMI.Checked := smColumns in FSearchTargets;
    SPSubMI.Checked := smStoredProcAndFunc in FSearchTargets;
    ViewsSubMI.Checked := smViews in FSearchTargets;
    TriggersSubMI.Checked := smTriggers in FSearchTargets;
    IndicesSubMI.Checked := smIndices in FSearchTargets;

    if FSearchTargets = AllSearchTargets then
      SearchAllMI.Checked := True
    else
      if FSearchTargets = [smSchemata] then
        SearchSchemataMI.Checked := True
      else
        if FSearchTargets = [smTables, smStoredProcAndFunc, smViews, smTriggers] then
          SearchAssetsMI.Checked := True
        else
          if FSearchTargets = [smColumns, smIndices] then
            SearchColumnsMI.Checked := True
          else
            CustomMI.Checked := True;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SaveOptions;

var
  Provider: IOptionProvider;
  S: string;

begin
  // Store the new search options.
  Provider := GetOptionProvider;
  if Assigned(Provider) then
  begin
    S := GetSetProp(Self, 'SearchTargets');
    Provider.OptionAsString['SchemaSearchTargets'] := S;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SetPopupMenuEditEntries(PopupMenuEditEntries: Boolean);

begin
  FPopupMenuEditEntries := PopupMenuEditEntries;

  if (not (FPopupMenuEditEntries)) then
  begin
    EditMI.Visible := False;
    DropMI.Visible := False;
    CreateNewSchemaMI.Visible := False;
    CreateNewTableMI.Visible := False;
    CreateNewViewMI.Visible := False;
    CreateNewStoredProcedureMI.Visible := False;
    N1.Visible := False;
  end
  else
  begin
    EditMI.Visible := True;
    DropMI.Visible := True;
    CreateNewSchemaMI.Visible := True;
    CreateNewTableMI.Visible := True;
    CreateNewViewMI.Visible := True;
    CreateNewStoredProcedureMI.Visible := True;
    N1.Visible := True;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

function TSchemataFrame.GetPopupMenuEditEntries: Boolean;

begin
  Result := FPopupMenuEditEntries;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.FillSpacerPnl;

var
  Shape: TTntShape;

begin
  Shape := TTntShape.Create(self);
  Shape.Parent := SpacerPnl;
  Shape.Align := alClient;
  Shape.Pen.Color := clWhite;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.ReloadSchemaTree;

begin
  FillSchemaTree('', True);

  if (Assigned(FSchemaTreeReloaded)) then
    FSchemaTreeReloaded(self);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.GetExpandedNodes(NodesList: TTntStringList; Tree: TVirtualStringTree; Node: PVirtualNode);

var
  caption, state: WideString;
  NodeData: ^TObject;

begin
  if (Node = nil) then
    Exit;

  if (Tree.Expanded[Node]) or
    (Tree.Selected[Node]) or
    (Tree.FocusedNode = Node) then
  begin
    caption := '';
    if (Assigned(Tree.OnGetText)) then
      CallOnGetText(Tree, Node, caption)
    else
      Exit;

    state := '';
    if (Tree.Selected[Node]) then
      state := 'S' + state;
    if (Tree.Expanded[Node]) then
      state := 'E' + state;
    if (Tree.FocusedNode = Node) then
      state := 'F' + state;

    NodeData := Tree.GetNodeData(Node);
    if (NodeData <> nil) then
      if (NodeData^ <> nil) then
        if (NodeData^ is TMYX_SCHEMA) then
          state := '1' + state
        else
          if (NodeData^ is TMYX_SCHEMA_TABLE) then
            state := '2' + state
          else
            if (NodeData^ is TMYX_SCHEMA_TABLE_COLUMN) then
              state := '3' + state;

    if (caption <> '') then
      NodesList.Add(state + '=' + caption);
  end;

  //Get next Child
  GetExpandedNodes(NodesList, Tree, Node.FirstChild);

  //Get next Sibling
  GetExpandedNodes(NodesList, Tree, Node.NextSibling);
end;

//----------------------------------------------------------------------------------------------------------------------

function TSchemataFrame.ReExpandedNodes(NodesList: TTntStringList; index: Integer;
  Tree: TVirtualStringTree; Node: PVirtualNode): Integer;
var
  caption: WideString;
  NodeData: ^TObject;
  NodeType: WideString;
begin
  if (Node = nil) or (index >= NodesList.Count) then
  begin
    Result := index;
    Exit;
  end;

  caption := '';
  if (Assigned(Tree.OnGetText)) then
    CallOnGetText(Tree, Node, caption)
  else
  begin
    Result := index;
    Exit;
  end;

  if (caption = NodesList.ValueFromIndex[index]) then
  begin
    //Check NodeType
    NodeData := Tree.GetNodeData(Node);
    NodeType := '-';

    if (NodeData <> nil) then
      if (NodeData^ <> nil) then
        if (NodeData^ is TMYX_SCHEMA) then
          NodeType := '1'
        else
          if (NodeData^ is TMYX_SCHEMA_TABLE) then
            NodeType := '2'
          else
            if (NodeData^ is TMYX_SCHEMA_TABLE_COLUMN) then
              NodeType := '3';

    if (Pos(NodeType, NodesList.Names[index]) > 0) then
    begin
      if (Pos('E', NodesList.Names[index]) > 0) then
      begin
        if (NodeType = '1') then
          RefreshTableNames(TSchemaVirtualNode.Create(Node, TMYX_SCHEMA(NodeData^)))
        else
          Tree.Expanded[Node] := True;
      end;

      if (Pos('S', NodesList.Names[index]) > 0) then
        Tree.Selected[Node] := True;

      if (Pos('F', NodesList.Names[index]) > 0) then
        Tree.FocusedNode := Node;

      inc(index);
    end;
  end;

  //Get next Child
  index := ReExpandedNodes(NodesList, index, Tree, Node.FirstChild);

  //Get next Sibling
  index := ReExpandedNodes(NodesList, index, Tree, Node.NextSibling);

  //If the node was not found, continue with the next
  {if(Found=0)then
  begin
    Result := ReExpandedNodes(NodesList, StartIndex+1, Tree, Node);
  end
  else}
  Result := index;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.FillSchemaTree(searchStr: WideString; ReloadSchemata: Boolean);

begin
  if Assigned(FMySQLConnection) and FMySQLConnection.Connected then
  begin
    if (CatalogList = nil) or (ReloadSchemata) then
    begin
      // Port: one catalog fetch at a time. Each reload used to queue another fetch, and each of them rebuilt the
      // tree in turn; requests made meanwhile are now answered by one more fetch after the current one, which
      // gives the same final tree.
      if FCatalogFetching then
      begin
        if ReloadSchemata then
          FReloadAgain := True;
        Exit;
      end;

      //Store current selected and expanded nodes
      ExpandedNodesList.Clear;
      GetExpandedNodes(ExpandedNodesList,
        CatalogVST, CatalogVST.GetFirst);

      FLastVerticalOffset := CatalogVST.OffsetY;
      ClearCatalogTree;

      if (CatalogList <> nil) then
      begin
        // Port: fetch threads may still fill its schema objects.
        RetireObject(CatalogList);
        CatalogList := nil;
        // Their schemata are no longer in the tree; new ones may be fetched again.
        FPendingSchemas.Clear;
      end;

      // (Re-)load CatalogList, AllowDuplicatedKindOfData
      FCatalogFetching := True;
      FCatalogError := nil;
      try
        FMySQLConnection.FetchData(dkCatalogSchema, GetCatalogList, RefreshCatalogList, nil,
          _('Fetching Catalogs/Schemata data ...'), False, True);
      except
        FCatalogFetching := False;
        raise;
      end;
    end
    else
    begin
      // Refresh SchemaTree
      LockSchemaTreeExpansion := False;
      try
        ExpandSchemaOnLaunch := FDefaultSchema;
        RebuildSchemaTree(FMySQLConnection.MajorVersion, CatalogList, CurrentCatalog, searchStr);
      finally
        LockSchemaTreeExpansion := True;
      end;
    end;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.GetCatalogList(Sender: TObject);

var
  Catalogs: PMYX_CATALOGS;

begin
  // Port: an error is raised again by RefreshCatalogList in the main thread, after it has cleaned up.
  try
    Catalogs := myx_get_catalogs(TFetchDataThread(Sender).Connection.MySQL);
    if (Catalogs = nil) then
      raise EMyxSQLError.Create(_('Could not fetch Catalogs/Schemata data.'),
        myx_mysql_errno(TFetchDataThread(Sender).Connection.MySQL),
        myx_mysql_error(TFetchDataThread(Sender).Connection.MySQL));

    try
      CatalogList := TMYX_CATALOGS.Create(Catalogs);
    finally
      myx_free_catalogs(Catalogs);
    end;
  except
    FCatalogError := AcquireExceptionObject;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.RefreshCatalogList(Sender: TObject);

var
  Error: TObject;

begin
  FCatalogFetching := False;
  Error := FCatalogError;
  FCatalogError := nil;

  if Error = nil then
  begin
    FillSchemaTree();

    // Update the current schema reference.
    DefaultSchema := FDefaultSchema;
    CatalogVST.OffsetY := FLastVerticalOffset;
  end;

  // Port: reloads requested while fetching (see FillSchemaTree).
  if FReloadAgain then
  begin
    FReloadAgain := False;
    FillSchemaTree('', True);
  end;

  if Assigned(Error) then
    raise Error;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.RefreshCatalogsSchemataListMIClick(Sender: TObject);

begin
  ReloadSchemaTree;
end;

//----------------------------------------------------------------------------------------------------------------------

function SortSchemaList(Item1, Item2: Pointer): Integer;

begin
  SortSchemaList := CompareStr(TMYX_SCHEMA(Item1).schema_name, TMYX_SCHEMA(Item2).schema_name);
end;

//----------------------------------------------------------------------------------------------------------------------

function StrMatchesSearchStr(Str: WideString; searchStr: WideString): Boolean;

begin
  StrMatchesSearchStr := True;

  if (searchStr <> '') then
    StrMatchesSearchStr := (myx_match_pattern(Str, searchStr, 0, 0) <> 0);
end;

//----------------------------------------------------------------------------------------------------------------------

function AddSchemaToCatalogTree(MySQLMajorVersion: Integer; TreeView: TVirtualStringTree;
  CatalogNode: PVirtualNode; Catalog: TMYX_CATALOG; Schema: TMYX_SCHEMA;
  searchStr: WideString; ShowSchemaAssets: Boolean;
  ShowTablesOnSchemaExpansion: Boolean): PVirtualNode;
var
  SchemaNode, Node: PVirtualNode;
begin
  SchemaNode := TreeView.AddChild(CatalogNode, Schema);

  if (ShowSchemaAssets) then
  begin
    //Add SchemaSubNodes

    //Add Tables node and subnode dummy, so the user can expand the node
    Node := TreeView.AddChild(SchemaNode,
      TSchemaSubNode.Create(Catalog, Schema, TSNTables));

    TreeView.AddChild(Node);

    //Add Indices
    Node := TreeView.AddChild(SchemaNode,
      TSchemaSubNode.Create(Catalog, Schema, TSNIndices));

    TreeView.AddChild(Node);

    //MySQL 5.0 (not now)
    if (MySQLMajorVersion >= 5 + 100) then
    begin
      TreeView.AddChild(SchemaNode,
        TSchemaSubNode.Create(Catalog, Schema, TSNViews));
      TreeView.AddChild(SchemaNode,
        TSchemaSubNode.Create(Catalog, Schema, TSNStoredProcedures));
      TreeView.AddChild(SchemaNode,
        TSchemaSubNode.Create(Catalog, Schema, TSNEvents));
    end;

    {AddTreeViewChildNode(TreeView, SchemaNode, 'Developer Docs', 18,
      TSchemaSubNode.Create(Schema, TSNDevDocs));}

    //Add Users
    TreeView.AddChild(SchemaNode,
      TSchemaSubNode.Create(Catalog, Schema, TSNUsers));
  end
  else
    if (ShowTablesOnSchemaExpansion) then
      TreeView.AddChild(SchemaNode);

  Result := SchemaNode;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.RebuildSchemaTree(MySQLMajorVersion: Integer; CatalogList: TMYX_CATALOGS; Catalog: TMYX_CATALOG;
  searchStr: WideString);
  
var
  I, J, K: Integer;
  SchemaName: WideString;
  Found: boolean;
  PCatalogNode, PNode: PVirtualNode;
  AddedSchema: TMYX_SCHEMA;

begin
  if (CatalogList = nil) then
    Exit;

  PCatalogNode := nil;

  CatalogVST.BeginUpdate;
  try
    ClearCatalogTree;

    if (Catalog = nil) then
    begin
      for I := 0 to CatalogList.Catalogs.Count - 1 do
      begin
        for J := 0 to CatalogList.Catalogs[I].schemata.Count - 1 do
          if (StrMatchesSearchStr(
            CatalogList.Catalogs[I].schemata[J].schema_name, searchStr)) then
          begin
            PNode := AddSchemaToCatalogTree(MySQLMajorVersion, CatalogVST,
              PCatalogNode, CatalogList.Catalogs[I],
              CatalogList.Catalogs[I].schemata[J], searchStr,
              FShowSchemaAssets, FShowAssetsOnSchemaExpansion);

            if (CatalogList.Catalogs[I].catalog_name = LastCatalogName) and
              (CatalogList.Catalogs[I].schemata[J].schema_name = LastSchemaName) then
            begin
              CatalogVST.Selected[PNode] := True;
              CatalogVST.FocusedNode := PNode;
            end;

            if (CompareText(ExpandSchemaOnLaunch,
              CatalogList.Catalogs[I].schemata[J].schema_name) = 0) then
            begin
              ExpandSchemaOnLaunch := '';
              CatalogVST.Expanded[PNode] := True;
            end;
          end;

        for J := 0 to SchemaPatterns.Count - 1 do
        begin
          if (CompareText(
            Copy(SchemaPatterns[J], 1, Pos('/', SchemaPatterns[J]) - 1),
            CatalogList.Catalogs[I].catalog_name) = 0) then
          begin
            Found := False;
            SchemaName := Copy(SchemaPatterns[J], Pos('/', SchemaPatterns[J]) + 1,
              Length(SchemaPatterns[J]));

            for K := 0 to CatalogList.Catalogs[I].schemata.Count - 1 do
              if (CompareText(SchemaName,
                CatalogList.Catalogs[I].schemata[K].escaped_schema_name) = 0) then
              begin
                Found := True;
                break;
              end;

            if not Found and StrMatchesSearchStr(SchemaName, searchStr) then
            begin
              // Patterns for user rights must not be impicitely escaped. The user must do this explicitely.
              AddedSchema := TMYX_SCHEMA.create(SchemaName, SchemaName, CatalogList.Catalogs[I].catalog_name,
                nil, nil, nil);

              AddedSchemataList.Add(AddedSchema);

              PNode := AddSchemaToCatalogTree(MySQLMajorVersion, CatalogVST,
                PCatalogNode, CatalogList.Catalogs[I],
                AddedSchema, searchStr, FShowSchemaAssets,
                FShowAssetsOnSchemaExpansion);

              if (CatalogList.Catalogs[I].catalog_name = LastCatalogName) and
                (SchemaName = LastSchemaName) then
              begin
                CatalogVST.FocusedNode := PNode;
                CatalogVST.ClearSelection;
                CatalogVST.Selected[PNode] := True;
              end;
            end;
          end;
        end;

        if (PCatalogNode <> nil) then
          if (CatalogVST.ChildCount[PCatalogNode] > 0) then
            CatalogVST.Expanded[PCatalogNode] := True
          else
            CatalogVST.DeleteNode(PCatalogNode);
      end;
    end;

    //Re-expand tree nodes
    ThreadsDisabled := True;
    try
      ReExpandedNodes(ExpandedNodesList, 0, CatalogVST, CatalogVST.GetFirst);
    finally
      ThreadsDisabled := False;
    end;
  finally
    CatalogVST.EndUpdate;
  end;

  if (CatalogVST.FocusedNode <> nil) then
    CatalogVST.ScrollIntoView(CatalogVST.FocusedNode, True);

  SetDefaultSchema(FDefaultSchema);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.FetchSchemaTablesFromNode(FMySQLConnection: TMySQLConn; SchemaNode: TSchemaVirtualNode);

// Port: runs in a fetch thread or, while the tree is rebuilt, in the main thread. Only fills the schema object; the
// tree is changed by the caller in the main thread. FFetchLock is held only while fetching (the original held
// FSearchLock, which the main thread also took for every tree change).

var
  SchemaTables: PMYX_SCHEMA_TABLES;
  SchemaSPs: PMYX_SCHEMA_STORED_PROCEDURES;
  Tables: TMYX_SCHEMA_TABLES;
  SPs: TMYX_SCHEMA_STORED_PROCEDURES;

begin
  FFetchLock.Acquire;
  try
    // Port: fetched by another thread in the meantime.
    if SchemaNode.Schema.schema_tables <> nil then
      Exit;

    SchemaTables := myx_get_schema_tables(FMySQLConnection.MySQL, '', SchemaNode.Schema.schema_name);
    if (SchemaTables = nil) then
      raise EMyxSQLError.Create(_('Could not fetch schema tables.'),
        myx_mysql_errno(FMySQLConnection.MySQL),
        myx_mysql_error(FMySQLConnection.MySQL));

    try
      Tables := TMYX_SCHEMA_TABLES.create(SchemaTables);
    finally
      myx_free_schema_tables(SchemaTables);
    end;

    try
      SchemaSPs := myx_get_schema_sps(FMySQLConnection.MySQL, '', SchemaNode.Schema.schema_name);
      // Port: the original tested SchemaTables here.
      if (SchemaSPs = nil) then
        raise EMyxSQLError.Create(_('Could not fetch stored procedures.'),
          myx_mysql_errno(FMySQLConnection.MySQL),
          myx_mysql_error(FMySQLConnection.MySQL));

      try
        SPs := TMYX_SCHEMA_STORED_PROCEDURES.create(SchemaSPs);
      finally
        myx_free_schema_sps(SchemaSPs);
      end;
    except
      Tables.Free;
      raise;
    end;

    // Port: procedures first, the main thread takes assigned tables as a sign that both are there.
    SchemaNode.Schema.schema_sps := SPs;
    SchemaNode.Schema.schema_tables := Tables;
  finally
    FFetchLock.Release;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.FetchSchemaTables(Sender: TObject);

// Port: runs in the fetch thread. The original disabled the search input here (from the thread); RefreshTableNames
// does that now. An error is raised again by the refresh method in the main thread, after it has cleaned up.

var
  SchemaNode: TSchemaVirtualNode;

begin
  SchemaNode := TSchemaVirtualNode(TFetchDataThread(Sender).Target);
  try
    FetchSchemaTablesFromNode(TFetchDataThread(Sender).Connection, SchemaNode);
  except
    SchemaNode.FetchError := AcquireExceptionObject;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.FetchSchemaTablesNoLock(Sender: TObject);

// Port: the search's fetch method. Same as FetchSchemaTables now (the search no longer holds a lock).

begin
  FetchSchemaTables(Sender);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SchemaTablesFetched(Sender: TObject);

var
  SchemaNode: TSchemaVirtualNode;
  Error: TObject;

begin
  SchemaNode := TSchemaVirtualNode(TFetchDataThread(Sender).Target);
  Error := SchemaNode.FetchError;
  SchemaNode.FetchError := nil;
  FPendingSchemas.Remove(SchemaNode.Schema);
  try
    // Port: the node may be gone; then fill the schema's current node, if there is one.
    if (Error = nil) and not NodeIsCurrent(SchemaNode) then
      SchemaNode.Node := FindTablesNode(SchemaNode.Schema);
    if (Error = nil) and Assigned(SchemaNode.Node) then
    begin
      RefreshTableNames(SchemaNode); // Frees SchemaNode.
      SchemaNode := nil;
    end;
  finally
    EndTablesFetch(SchemaNode);
  end;

  if Assigned(Error) then
    raise Error;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SchemaTablesFetchedForSearch(Sender: TObject);

// Port: SearchFetched cleans up after this, in every case.

var
  SchemaNode: TSchemaVirtualNode;
  Error: TObject;

begin
  SchemaNode := TSchemaVirtualNode(TFetchDataThread(Sender).Target);
  Error := SchemaNode.FetchError;
  SchemaNode.FetchError := nil;
  if Assigned(Error) then
    raise Error;

  if NodeIsCurrent(SchemaNode) then
    FillTableNamesDirectly(SchemaNode);
end;

//----------------------------------------------------------------------------------------------------------------------

function TSchemataFrame.NodeIsCurrent(SchemaNode: TSchemaVirtualNode): Boolean;

// Port: True if the node kept by a fetch is still in the tree, i.e. the tree has not been cleared since.

begin
  Result := SchemaNode.Generation = FTreeGeneration;
end;

//----------------------------------------------------------------------------------------------------------------------

function TSchemataFrame.FindTablesNode(Schema: TMYX_SCHEMA): PVirtualNode;

// Port: the node that shows the tables of Schema in the current tree (the schema node, or its "Tables" node when
// the schema assets are shown), if it has not been filled yet. Otherwise nil.

var
  Node, Child: PVirtualNode;
  NodeData, ChildData: ^TObject;

begin
  Result := nil;
  Node := CatalogVST.RootNode.FirstChild;
  while Assigned(Node) and (Result = nil) do
  begin
    NodeData := CatalogVST.GetNodeData(Node);
    if NodeData^ = Schema then
    begin
      if FShowAssetsOnSchemaExpansion then
        Result := Node
      else
      begin
        Child := Node.FirstChild;
        while Assigned(Child) do
        begin
          ChildData := CatalogVST.GetNodeData(Child);
          if (ChildData^ is TSchemaSubNode) and (TSchemaSubNode(ChildData^).SubNodeType = TSNTables) then
          begin
            Result := Child;
            Break;
          end;
          Child := Child.NextSibling;
        end;
      end;
    end;
    Node := Node.NextSibling;
  end;

  // Only a node that still has its placeholder child (or none) is filled.
  if Assigned(Result) and Assigned(Result.FirstChild) then
  begin
    ChildData := CatalogVST.GetNodeData(Result.FirstChild);
    if ChildData^ <> nil then
      Result := nil;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.BeginFetch(SchemaNode: TSchemaVirtualNode);

// Port: called in the main thread before SchemaNode is handed to a fetch thread.

begin
  Inc(FPendingFetches);
  SchemaNode.Generation := FTreeGeneration;
  SchemaNode.FetchError := nil;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.EndFetch;

// Port: called in the main thread when a fetch thread no longer touches its schema object.

begin
  Dec(FPendingFetches);
  if FPendingFetches <= 0 then
  begin
    FPendingFetches := 0;
    FRetiredObjects.Clear;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.EndTablesFetch(SchemaNode: TSchemaVirtualNode);

// Port: ends a table fetch started by RefreshTableNames. SchemaNode is freed unless it is nil already.

begin
  if Assigned(SchemaNode) then
  begin
    FPendingSchemas.Remove(SchemaNode.Schema);
    SchemaNode.Free;
  end;
  Dec(FExpandFetches);
  if FExpandFetches <= 0 then
  begin
    FExpandFetches := 0;
    // Reenabled seach input.
    AdvancedEdit.Enabled := True;
  end;
  EndFetch;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.RetireObject(AObject: TObject);

// Port: frees AObject, or keeps it until no fetch thread can write into it any more.

begin
  if FPendingFetches > 0 then
    FRetiredObjects.Add(AObject)
  else
    AObject.Free;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.RefreshTableNames(SchemaNode: TSchemaVirtualNode);

var
  I, J: Integer;
  TreeNode: PVirtualNode;
  WasExpanded: Boolean;

begin
  if (SchemaNode.schema.schema_tables = nil) and (not (ThreadsDisabled)) then
  begin
    // Port: a schema is fetched once at a time; the running fetch fills the node.
    if FPendingSchemas.IndexOf(SchemaNode.Schema) >= 0 then
    begin
      SchemaNode.Free;
      Exit;
    end;

    BeginFetch(SchemaNode);
    FPendingSchemas.Add(SchemaNode.Schema);
    Inc(FExpandFetches);
    // Do not allow the user to start a search until this operation is finished.
    // Port: done here, the original did it in the fetch thread.
    AdvancedEdit.Enabled := False;
    try
      // Port: other schemata may be fetched at the same time (AllowDuplicatedKindOfData); the original dropped the
      // request and left the node empty.
      FMySQLConnection.FetchData(dkSchemaTables,
        FetchSchemaTables, SchemaTablesFetched,
        SchemaNode, _('Fetching assets ...'),
        False, True);
    except
      EndTablesFetch(SchemaNode);
      raise;
    end;
  end
  else
  begin
    //If ThreadsDisabled is turned on, fetch SchemaTables now
    if (SchemaNode.schema.schema_tables = nil) and (ThreadsDisabled) then
    begin
      // Port: unless a fetch thread is fetching it; that fills the node when it returns.
      if FPendingSchemas.IndexOf(SchemaNode.Schema) >= 0 then
      begin
        SchemaNode.Free;
        Exit;
      end;
      try
        FetchSchemaTablesFromNode(FMySQLConnection, SchemaNode);
      except
        SchemaNode.Free;
        raise;
      end;
    end;

    try
      CatalogVST.BeginUpdate;
      try
        // Attach tables to schema node
        WasExpanded := CatalogVST.Expanded[SchemaNode.Node];
        CatalogVST.DeleteChildren(SchemaNode.Node);
        for I := 0 to SchemaNode.schema.schema_tables.schema_tables.Count - 1 do
        begin
          TreeNode := CatalogVST.AddChild(SchemaNode.Node,
            SchemaNode.schema.schema_tables.schema_tables[I]);

          for J := 0 to SchemaNode.schema.schema_tables.schema_tables[I].columns.Count - 1 do
            CatalogVST.AddChild(TreeNode,
              SchemaNode.schema.schema_tables.schema_tables[I].columns[J]);

          if (SelectTableAfterTablesNodeExpand <> '') then
            if (SchemaNode.schema.schema_tables.schema_tables[I].table_name =
              SelectTableAfterTablesNodeExpand) then
            begin
              CatalogVST.ClearSelection;
              CatalogVST.Selected[TreeNode] := True;
              CatalogVST.FocusedNode := TreeNode;
              CatalogVST.ScrollIntoView(TreeNode, False);

              SelectTableAfterTablesNodeExpand := '';
            end;
        end;

        for I := 0 to SchemaNode.Schema.schema_sps.schema_sps.Count-1 do
          with SchemaNode.schema.schema_sps do
          begin
            TreeNode := CatalogVST.AddChild(SchemaNode.Node,
              schema_sps[I]);

            for J := 0 to schema_sps[I].params.Count-1 do
              CatalogVST.AddChild(TreeNode,
                schema_sps[I].params[J]);
          end;

        // Restore expansion state.
        CatalogVST.Expanded[SchemaNode.Node] := WasExpanded;
      finally
        CatalogVST.EndUpdate;
      end;
    finally
      SchemaNode.Free;
    end;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.FillTableNamesDirectly(SchemaNode: TSchemaVirtualNode);

// This is a specialized method to fill table nodes for a schema. It is only called during search.

var
  I, J: Integer;
  TreeNode: PVirtualNode;
  
begin
  CatalogVST.BeginUpdate;
  try
    // Attach tables to schema node
    CatalogVST.DeleteChildren(SchemaNode.Node);
    for I := 0 to SchemaNode.schema.schema_tables.schema_tables.Count - 1 do
    begin
      TreeNode := CatalogVST.AddChild(SchemaNode.Node, SchemaNode.schema.schema_tables.schema_tables[I]);

      for J := 0 to SchemaNode.schema.schema_tables.schema_tables[I].columns.Count - 1 do
        CatalogVST.AddChild(TreeNode, SchemaNode.schema.schema_tables.schema_tables[I].columns[J]);
    end;

    for I := 0 to SchemaNode.Schema.schema_sps.schema_sps.Count-1 do
      with SchemaNode.schema.schema_sps do
      begin
        TreeNode := CatalogVST.AddChild(SchemaNode.Node, schema_sps[I]);
        for J := 0 to schema_sps[I].params.Count-1 do
          CatalogVST.AddChild(TreeNode, schema_sps[I].params[J]);
      end;

  finally
    CatalogVST.EndUpdate;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.FetchSchemaIndices(Sender: TObject);

// Port: runs in the fetch thread; see FetchSchemaTables for the lock and the error.

var
  SchemaIndices: PMYX_SCHEMA_INDICES;
  SchemaNode: TSchemaVirtualNode;

begin
  SchemaNode := TSchemaVirtualNode(TFetchDataThread(Sender).Target);
  try
    FFetchLock.Acquire;
    try
      if SchemaNode.Schema.schema_indices <> nil then
        Exit;

      SchemaIndices := myx_get_schema_indices(TFetchDataThread(Sender).Connection.MySQL,
        '', SchemaNode.Schema.schema_name);
      if (SchemaIndices = nil) then
        raise EMyxSQLError.Create(_('Could not fetch Schema Indices.'),
          myx_mysql_errno(TFetchDataThread(Sender).Connection.MySQL),
          myx_mysql_error(TFetchDataThread(Sender).Connection.MySQL));

      try
        SchemaNode.Schema.schema_indices :=
          TMYX_SCHEMA_INDICES.create(SchemaIndices);
      finally
        myx_free_schema_indices(SchemaIndices);
      end;
    finally
      FFetchLock.Release;
    end;
  except
    SchemaNode.FetchError := AcquireExceptionObject;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SchemaIndicesFetched(Sender: TObject);

var
  SchemaNode: TSchemaVirtualNode;
  Error: TObject;

begin
  SchemaNode := TSchemaVirtualNode(TFetchDataThread(Sender).Target);
  Error := SchemaNode.FetchError;
  SchemaNode.FetchError := nil;
  try
    // Port: a node that is gone is not filled.
    if (Error = nil) and NodeIsCurrent(SchemaNode) then
    begin
      RefreshIndicesNames(SchemaNode); // Frees SchemaNode.
      SchemaNode := nil;
    end;
  finally
    SchemaNode.Free;
    EndFetch;
  end;

  if Assigned(Error) then
    raise Error;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.RefreshIndicesNames(SchemaNode: TSchemaVirtualNode);

var
  i, j: Integer;
  IndexNode: PVirtualNode;

begin
  if (SchemaNode.schema.schema_indices = nil) then
  begin
    BeginFetch(SchemaNode);
    try
      FMySQLConnection.FetchData(dkSchemaIndices,
        FetchSchemaIndices, SchemaIndicesFetched,
        SchemaNode, 'Fetching Indices ...',
        False, True);
    except
      SchemaNode.Free;
      EndFetch;
      raise;
    end;
  end
  else
  begin
    try
      CatalogVST.BeginUpdate;
      try
        //Attach tables to schema node
        CatalogVST.DeleteChildren(SchemaNode.Node);
        for i := 0 to SchemaNode.schema.schema_indices.indices.Count - 1 do
        begin
          IndexNode := CatalogVST.AddChild(SchemaNode.Node,
            SchemaNode.schema.schema_indices.indices[i]);

          for j := 0 to SchemaNode.schema.schema_indices.indices[i].index_columns.Count - 1 do
            CatalogVST.AddChild(IndexNode,
              SchemaNode.schema.schema_indices.indices[i].index_columns[j]);

          CatalogVST.Expanded[SchemaNode.Node] := True;
        end;
      finally
        CatalogVST.EndUpdate;
      end;
    finally
      SchemaNode.Free;
    end;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.CreateNewSchemaMIClick(Sender: TObject);

var
  name: WideString;

begin
  name := '';

  if (ShowModalEditDialog(_('Create new Schema'),
    _('Please enter a name for the new schema.'),
    myx_mtEdit, 'OK'#13#10'Cancel',
    True, _('Schema name:'), name) = 1) then
  begin
    if (name <> '') then
    begin
      FMySQLConnection.ExecuteDirect('CREATE DATABASE `' + name + '`', 1000);

      ReloadSchemaTree;

      FMySQLConnection.SchemaListChanged;
    end;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SchemaTreeViewPopupMenuPopup(Sender: TObject);

var
  NodeData: ^TObject;

begin
  if (CatalogVST.FocusedNode<>nil) and (CurrentSchema <> nil) then
  begin
    NodeData := CatalogVST.GetNodeData(CatalogVST.FocusedNode);

    if (NodeData<>nil) and (NodeData^<>nil) then
    begin
      EditMI.Enabled := 
        ((NodeData^ is TMYX_SCHEMA_TABLE) and
          (TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_BASE_TABLE)) or
        ((NodeData^ is TMYX_SCHEMA_TABLE) and
          (TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_VIEW) and
          (Assigned(FEditView))) or
        ((NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) and
          (Assigned(FEditStoredProcedure)));

      DropMI.Enabled := (NodeData^ is TMYX_SCHEMA) or
        (NodeData^ is TMYX_SCHEMA_TABLE) or
        (NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE);

      if (NodeData^ is TMYX_SCHEMA) then
      begin
        EditMI.Caption := _('Edit Schema');
        DropMI.Caption := _('Drop Schema');
        RenameMI.Caption := _('Rename Schema');
      end
      else
        if ((NodeData^ is TMYX_SCHEMA_TABLE) and
          (TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_BASE_TABLE)) then
        begin
          EditMI.Caption := _('Edit Table');
          DropMI.Caption := _('Drop Table');
          RenameMI.Caption := _('Rename Table');
        end
        else
          if ((NodeData^ is TMYX_SCHEMA_TABLE) and
            (TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_VIEW)) then
          begin
            EditMI.Caption := _('Edit View');
            DropMI.Caption := _('Drop View');
            RenameMI.Caption := _('Rename View');
          end
          else
            if ((NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) and
              (TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).sp_type=MSPT_PROCEDURE)) then
            begin
              EditMI.Caption := _('Edit Procedure');
              DropMI.Caption := _('Drop Procedure');
              RenameMI.Caption := _('Rename Procedure');
            end
            else
              if ((NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) and
                (TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).sp_type=MSPT_FUNCTION)) then
              begin
                EditMI.Caption := _('Edit Function');
                DropMI.Caption := _('Drop Function');
                RenameMI.Caption := _('Rename Function');
              end
              else
              begin
                EditMI.Caption := _('Edit');
                DropMI.Caption := _('Drop');
                RenameMI.Caption := _('Rename');
              end;
    end;
  end
  else
  begin
    EditMI.Enabled := False;
    DropMI.Enabled := False;
    RenameMI.Enabled := False;
  end;

      if FMySQLConnection<>nil then
      begin
        // 4.0
        if (FMySQLConnection.MajorVersion = 4) and (FMySQLConnection.MinorVersion = 0) then
        begin
        end
        else
          // >=4.1 <5.0
          if (FMySQLConnection.MajorVersion = 4) and (FMySQLConnection.MinorVersion > 0) then
          begin
          end
          else
            // 5.x
            if FMySQLConnection.MajorVersion = 5 then
            begin
            end

      end;

  if FMySQLConnection<>nil then
  begin
    CreateNewTableMI.Enabled := (CurrentSchema <> nil);
    CreateNewViewMI.Enabled := (CurrentSchema <> nil) and Assigned(FCreateView) and
      (FMySQLConnection.MajorVersion >= 5);
    CreateNewStoredProcedureMI.Enabled := (CurrentSchema <> nil) and Assigned(FCreateStoredProcedure) and
      (FMySQLConnection.MajorVersion >= 5);
  end
  else
  begin
    CreateNewTableMI.Enabled := False;
    CreateNewViewMI.Enabled := False;
    CreateNewStoredProcedureMI.Enabled := False;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.CreateNewTableMIClick(Sender: TObject);

begin
  if (Assigned(FCreateTable)) then
    FCreateTable(self)
  else
  begin
    if (CurrentCatalog = nil) then
      EditTable('', CurrentSchema.schema_name, '')
    else
      EditTable(CurrentCatalog.catalog_name, CurrentSchema.schema_name, '');
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.DoTableEditorApplyedChanges(Sender: TObject);

begin
  ReloadSchemaTree;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.EditTable(Catalog: WideString; Schema: WideString; Table: WideString);

begin
  if Assigned(MYXCommonOptions.Datatypes) then
  begin
    if (EditorTableForm = nil) then
    begin
      EditorTableForm := TEditorTableForm.Create(self);
      EditorTableForm.SetEditMode(DBMEditMode_Online, FMySQLConnection);
      EditorTableForm.OnApplyedChanges := DoTableEditorApplyedChanges
    end;

    EditorTableForm.SetDatabaseVersion(
      myx_get_mysql_major_version(FMySQLConnection.MySQL),
      myx_get_mysql_minor_version(FMySQLConnection.MySQL));

    EditorTableForm.EditSchemaTable(Catalog, Schema, Table,
      CurrentSchema.schema_tables);

    EditorTableForm.Show;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.CatalogVSTAfterCellPaint(Sender: TBaseVirtualTree;
  TargetCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex;
  CellRect: TRect);
var
  NodeData: ^TObject;
  TxtRect: TRect;
  x: Integer;
  PNGImg: TPNGObject;
begin
  NodeData := Sender.GetNodeData(Node);
  if (NodeData^ <> nil) then
  begin
    TxtRect := Sender.GetDisplayRect(Node, Column, True);

    x := TxtRect.Left - Sender.OffsetX;

    //Draw >
    if (Node.ChildCount > 0) or (vsHasChildren in Node.States) then
    begin
      if (Sender.Expanded[Node]) then
        TreeBtnOpenPNGImg.Draw(TargetCanvas,
          Rect(x - 16 - 12 - 1, CellRect.Top + 4, x - 16 - 4 - 1, CellRect.Top + 16 + 4))
      else
        TreeBtnClosedPNGImg.Draw(TargetCanvas,
          Rect(x - 16 - 12 - 1, CellRect.Top + 4, x - 16 - 4 - 1, CellRect.Top + 16 + 4))
    end;

    PNGImg := nil;
    if (NodeData^ is TMYX_SCHEMA) then
      PNGImg := SchemaPNGImg
    else
      if (NodeData^ is TSchemaSubNode) then
      begin
        if (TSchemaSubNode(NodeData^).SubNodeType = TSNTables) then
          PNGImg := TablePNGImg
        else
          if (TSchemaSubNode(NodeData^).SubNodeType = TSNIndices) then
            PNGImg := IndexPNGImg
          else
            if (TSchemaSubNode(NodeData^).SubNodeType = TSNUsers) then
              PNGImg := UserPNGImg;
      end
      else
        if (NodeData^ is TMYX_SCHEMA_TABLE) then
        begin
          if(TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_VIEW)then
            PNGImg := ViewPNGImg
          else
            PNGImg := TablePNGImg;
        end
        else
          if (NodeData^ is TMYX_SCHEMA_TABLE_COLUMN) then
          begin
            if (TMYX_SCHEMA_TABLE_COLUMN(NodeData^).primary_key = 1) then
              PNGImg := ColumnPKPNGImg
            else
              PNGImg := ColumnPNGImg;
          end
          else
            if (NodeData^ is TMYX_TABLE_INDEX) then
              PNGImg := IndexPNGImg
            else
              if (NodeData^ is TMYX_TABLE_INDEX_COLUMN) then
                PNGImg := ColumnPNGImg
              else
                if (NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) then
                  PNGImg := SPPNGImg;

    if PNGImg<>nil then
      PNGImg.Draw(TargetCanvas,
        Rect(x - 16 - 1, CellRect.Top + 1, x - 1, CellRect.Top + 17));
  end;
end;

procedure TSchemataFrame.CatalogVSTGetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: String);

var
  NodeData: ^TObject;

begin
  NodeData := Sender.GetNodeData(Node);
  if (NodeData <> nil) then
    if (NodeData^ <> nil) then
    begin
      Font.Style := [];

      if (NodeData^ is TMYX_SCHEMA) then
      begin
        if FShowEscapedNames then
          CellText := TMYX_SCHEMA(NodeData^).escaped_schema_name
        else
          CellText := TMYX_SCHEMA(NodeData^).schema_name;
      end
      else
        if (NodeData^ is TSchemaSubNode) then
        begin
          if (TSchemaSubNode(NodeData^).SubNodeType = TSNTables) then
            CellText := _('Tables')
          else
            if (TSchemaSubNode(NodeData^).SubNodeType = TSNIndices) then
              CellText := _('Indices')
            else
              if (TSchemaSubNode(NodeData^).SubNodeType = TSNUsers) then
                CellText := _('Users');
        end
        else
          if (NodeData^ is TMYX_SCHEMA_TABLE) then
            CellText := TMYX_SCHEMA_TABLE(NodeData^).table_name
          else
            if (NodeData^ is TMYX_SCHEMA_TABLE_COLUMN) then
              CellText := TMYX_SCHEMA_TABLE_COLUMN(NodeData^).column_name
            else
              if (NodeData^ is TMYX_TABLE_INDEX) then
                CellText := TMYX_TABLE_INDEX(NodeData^).key_name + ' (' +
                  TMYX_TABLE_INDEX(NodeData^).table_name + ')'
              else
                if (NodeData^ is TMYX_TABLE_INDEX_COLUMN) then
                  CellText := TMYX_TABLE_INDEX_COLUMN(NodeData^).column_name
                else
                  if (NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) then
                  begin
                    if TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).sp_type=MSPT_PROCEDURE then
                      CellText := TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).name
                    else
                      CellText := TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).name+': '+
                        TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).return_datatype;
                  end
                  else
                    if (NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE_PARAM) then
                      CellText := TMYX_SCHEMA_STORED_PROCEDURE_PARAM(NodeData^).name+
                        ' '+TMYX_SCHEMA_STORED_PROCEDURE_PARAM(NodeData^).datatype;
    end;
end;

procedure TSchemataFrame.CatalogVSTGetImageIndex(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Kind: TVTImageKind; Column: TColumnIndex;
  var Ghosted: Boolean; var ImageIndex: Integer);
begin
  ImageIndex := 0;
end;

procedure TSchemataFrame.CatalogVSTMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  HitInfo: THitInfo;
  TxtRect: TRect;
begin
  if (Sender.InheritsFrom(TBaseVirtualTree)) then
  begin
    TBaseVirtualTree(Sender).GetHitTestInfoAt(X, Y, True, HitInfo);

    if (HitInfo.HitNode <> nil) then
    begin
      TxtRect := TBaseVirtualTree(Sender).GetDisplayRect(
        HitInfo.HitNode, -1, True);

      if (X > TxtRect.Left - 16 - 16 - 1) and (X < TxtRect.Left - 16 - 1) and
        ((HitInfo.HitNode.ChildCount > 0) or (vsHasChildren in HitInfo.HitNode.States)) then
      begin
        TBaseVirtualTree(Sender).Expanded[HitInfo.HitNode] := 
          not (TBaseVirtualTree(Sender).Expanded[HitInfo.HitNode]);
      end;
    end
  end;
end;

procedure TSchemataFrame.CatalogVSTExpanding(Sender: TBaseVirtualTree; Node: PVirtualNode; var Allowed: Boolean);

var
  NodeData,
  ChildNodeData: ^TObject;
  
begin
  if (FShowAssetsOnSchemaExpansion) then
  begin
    NodeData := Sender.GetNodeData(Node);

    if (NodeData^ <> nil) then
      if (NodeData^ is TMYX_SCHEMA) then
      begin
        CurrentSchema := TMYX_SCHEMA(NodeData^);
        // Port: also when the tables are there but the node still has its placeholder child (the tree was rebuilt
        // while they were fetched).
        ChildNodeData := nil;
        if Assigned(Node.FirstChild) then
          ChildNodeData := Sender.GetNodeData(Node.FirstChild);
        if (TMYX_SCHEMA(NodeData^).schema_tables = nil) or
          (Assigned(ChildNodeData) and (ChildNodeData^ = nil)) then
          RefreshTableNames(TSchemaVirtualNode.Create(Node, TMYX_SCHEMA(NodeData^)));
      end
      else
        if tsLeftDblClick in Sender.TreeStates then
          Allowed := False;
  end
  else
  begin
    NodeData := Sender.GetNodeData(Node);

    //Expand Tables only if
    // Parent node is a TMYX_SCHEMA
    // The node itself holds a TSchemaSubNode of type TSNTables in Data
    // the first childnode's data is null
    if (NodeData^ <> nil) and (Sender.GetFirstChild(Node) <> nil) then
    begin
      ChildNodeData := Sender.GetNodeData(Sender.GetFirstChild(Node));

      if (TObject(NodeData^) is TSchemaSubNode) then
        if (TSchemaSubNode(NodeData^).SubNodeType = TSNTables) and
          (ChildNodeData^ = nil) then
        begin
          Sender.DeleteChildren(Node);
          RefreshTableNames(TSchemaVirtualNode.Create(
            Node, TSchemaSubNode(NodeData^).Schema));
        end;
    end;

    //Expand Indices only if
    // The node itself holds a TSchemaSubNode of type TSNIndices in Data
    // the first childnode's data is null
    if (NodeData^ <> nil) and (Sender.GetFirstChild(Node) <> nil) then
    begin
      ChildNodeData := Sender.GetNodeData(Sender.GetFirstChild(Node));

      if (TObject(NodeData^) is TSchemaSubNode) then
        if (TSchemaSubNode(NodeData^).SubNodeType = TSNIndices) and
          (ChildNodeData^ = nil) then
        begin
          Sender.DeleteChildren(Node);
          RefreshIndicesNames(TSchemaVirtualNode.Create(Node, TSchemaSubNode(NodeData^).Schema));
        end;
    end;
  end;
end;

procedure TSchemataFrame.CatalogVSTChange(Sender: TBaseVirtualTree;
  Node: PVirtualNode);
var
  NodeData, ParentNodeData: ^TObject;
  ParentNode: PVirtualNode;
begin
  //CurrentSchema := nil;
  CurrentTable := nil;

  NodeData := Sender.GetNodeData(Node);

  if (NodeData <> nil) then
    if (NodeData^ <> nil) then
      if (TObject(NodeData^) is TMYX_SCHEMA) then
      begin
        CurrentSchema := TMYX_SCHEMA(NodeData^);
      end
      else
        if (TObject(NodeData^) is TSchemaSubNode) then
        begin
          CurrentSchema := TSchemaSubNode(NodeData^).Schema;
        end
        else
          if (NodeData^ is TMYX_SCHEMA_TABLE) or
            (NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE)then
          begin
            ParentNode := Sender.NodeParent[Node];
            if (ParentNode <> nil) then
            begin
              ParentNodeData := Sender.GetNodeData(ParentNode);

              if (ParentNodeData <> nil) then
                if (ParentNodeData^ <> nil) then
                begin
                  if (TObject(ParentNodeData^) is TSchemaSubNode) then
                    CurrentSchema := TSchemaSubNode(ParentNodeData^).Schema
                  else
                    if (TObject(ParentNodeData^) is TMYX_SCHEMA) then
                      CurrentSchema := TMYX_SCHEMA(ParentNodeData^);
                end;

              if (CurrentSchema <> nil) then
                CurrentTable := TMYX_SCHEMA_TABLE(NodeData^);
            end;
          end;
end;

procedure TSchemataFrame.ClearCatalogTree;
var
  I: Integer;
begin
  // Port: nodes kept by fetches in progress are gone now.
  Inc(FTreeGeneration);
  CatalogVST.Clear;
  // Port: so are the nodes and, on a reload, the schema objects these refer to. The original kept them, and e.g.
  // "Edit All Stored Procedures" after a refresh of the tree read a freed schema. The selection and SetDefaultSchema
  // set them again when the tree is rebuilt.
  CurrentSchema := nil;
  CurrentTable := nil;
  FDefaultSchemaNode.Schema := nil;
  FDefaultSchemaNode.Node := nil;
  //Free mem for AddedSchemata
  // Port: unless fetch threads may still fill them.
  if FPendingFetches > 0 then
  begin
    AddedSchemataList.OwnsObjects := False;
    for I := 0 to AddedSchemataList.Count - 1 do
      RetireObject(AddedSchemataList[I]);
    AddedSchemataList.Clear;
    AddedSchemataList.OwnsObjects := True;
  end
  else
    AddedSchemataList.Clear;
end;

function TSchemataFrame.GetCatalogVSTFocusedObject(MatchClass: TClass = nil): TObject;
var
  NodeData: ^TObject;
begin
  Result := nil;

  if (CatalogVST.FocusedNode <> nil) then
  begin
    NodeData := CatalogVST.GetNodeData(CatalogVST.FocusedNode);
    if (NodeData <> nil) then
      if (NodeData^ <> nil) then
        if (NodeData^ is MatchClass) then
          Result := NodeData^;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.CatalogVSTPaintText(Sender: TBaseVirtualTree; const TargetCanvas: TCanvas; Node: PVirtualNode;
  Column: TColumnIndex; TextType: TVSTTextType);
  
begin
  if (FPaintDefaultSchemaBold) then
  begin
    if (TargetCanvas.Font.Style <> []) then
      TargetCanvas.Font.Style := [];

    if (FDefaultSchemaNode.Node = Node) then
      TargetCanvas.Font.Style := [fsBold];
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SetDefaultSchema(DefaultSchema: WideString);

var
  Node: PVirtualNode;
  NodeData: ^TObject;

begin
  FDefaultSchema := DefaultSchema;

  Node := CatalogVST.GetFirst;
  while (Node <> nil) do
  begin
    NodeData := CatalogVST.GetNodeData(Node);
    if (NodeData <> nil) and
      (NodeData^ <> nil) and
      (NodeData^ is TMYX_SCHEMA) and
      (TMYX_SCHEMA(NodeData^).schema_name = FDefaultSchema) then
    begin
      FDefaultSchemaNode.Schema := TMYX_SCHEMA(NodeData^);
      FDefaultSchemaNode.Node := Node;

      CatalogVST.InvalidateNode(Node);

      break;
    end
    else
      Node := CatalogVST.GetNextSibling(Node);
  end;

  if (FDefaultSchemaNode.Schema<>nil) and
    (FDefaultSchemaNode.Schema.schema_name<>FDefaultSchema) then
  begin
    FDefaultSchemaNode.Schema := nil;
    FDefaultSchemaNode.Node := nil;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SearchTerminated(Sender: TObject);

begin
  SearchThread := nil;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.StopSearch;

// Stops any pending or in progress search.

begin
  KillTimer(Handle, SearchTimer);
  FSearchString := '';

  // The main search thread never dead-locks. The code to execute is in the QB form too, so this
  // can (and must) check if the thread must be stopped.
  if Assigned(SearchThread) then
  begin
    SearchThread.Terminate;
    SearchThread := nil;

    // Don't wait here. The thread method is desigend to return as soon as possible when the thread is terminated.
    // Waiting means provoking an invalid handle error because of the FreeOnTerminate value.
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.GetSelectedTables(List: TWidestringList);

var
  SelectedNodes: TNodeArray;
  I: Integer;
  NodeData: ^TObject;
  ParentData: ^TObject;
  S: WideString;
  SchemaString: WideString;
  
begin
  List.Clear;
  SelectedNodes := CatalogVST.GetSortedSelection(True);
  for I := 0 to High(SelectedNodes) do
  begin
    NodeData := CatalogVST.GetNodeData(SelectedNodes[I]);

    if (NodeData^ is TMYX_SCHEMA_TABLE) then
    begin
      ParentData := CatalogVST.GetNodeData(SelectedNodes[I].Parent);
      if FDefaultSchema <> TMYX_SCHEMA(ParentData^).schema_name then
        SchemaString := QC + TMYX_SCHEMA(ParentData^).schema_name+ QC + '.'
      else
        SchemaString := '';

      S := SchemaString + QC + TMYX_SCHEMA_TABLE(NodeData^).table_name + QC;
      List.Add(S);
    end;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------
procedure TSchemataFrame.ResetCatalogDisplay;

var
  Node: PVirtualNode;

begin
  CatalogVST.BeginUpdate;
  try
    // Use the NoInit methods for walking the tree. This way only already existing nodes are traversed.
    // No need to make nodes visible that aren't loaded yet.
    Node := CatalogVST.GetFirstNoInit;
    while Assigned(Node) do
    begin
      CatalogVST.IsVisible[Node] := True;
      Node := CatalogVST.GetNextNoInit(Node);
    end;

    CatalogVST.FullCollapse;
    CatalogVST.Expanded[FDefaultSchemaNode.Node] := True;
  finally
   CatalogVST.EndUpdate;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.CatalogVSTCompareNodes(Sender: TBaseVirtualTree;
  Node1, Node2: PVirtualNode; Column: TColumnIndex; var Result: Integer);

var
  NodeData1, NodeData2: ^TObject;
  ParentNodeData: ^TObject;
  V1, V2: Integer;

begin
  NodeData1 := Sender.GetNodeData(Node1);
  NodeData2 := Sender.GetNodeData(Node2);
  ParentNodeData := Sender.GetNodeData(Node1.Parent);

  if (NodeData1^ is TMYX_SCHEMA) then
    V1 := 1
  else
    if (NodeData1^ is TMYX_SCHEMA_TABLE) then
    begin
      if (TMYX_SCHEMA_TABLE(NodeData1^).table_type=MSTT_BASE_TABLE) then
        V1 := 100
      else
        V1 := 1000;
    end
    else
      if (NodeData1^ is TMYX_SCHEMA_STORED_PROCEDURE) then
        V1 := 10000
      else
        V1 := 100000;


  if (NodeData2^ is TMYX_SCHEMA) then
    V2 := 1
  else
    if (NodeData2^ is TMYX_SCHEMA_TABLE) then
    begin
      if (TMYX_SCHEMA_TABLE(NodeData2^).table_type=MSTT_BASE_TABLE) then
        V2 := 100
      else
        V2 := 1000;
    end
    else
      if (NodeData2^ is TMYX_SCHEMA_STORED_PROCEDURE) then
        V2 := 10000
      else
        V2 := 100000;

  if (V1=v2) then
  begin
    if (NodeData1^ is TMYX_SCHEMA_TABLE_COLUMN) and
      (NodeData2^ is TMYX_SCHEMA_TABLE_COLUMN) and
      (ParentNodeData^ is TMYX_SCHEMA_TABLE) then
      Result := TMYX_SCHEMA_TABLE(ParentNodeData^).columns.IndexOf(NodeData1^)-
        TMYX_SCHEMA_TABLE(ParentNodeData^).columns.IndexOf(NodeData2^)
    else
      Result := WideCompareText(TVirtualStringTree(Sender).Text[Node1, Column],
        TVirtualStringTree(Sender).Text[Node2, Column]{$IFDEF MSWINDOWS}, LOCALE_USER_DEFAULT{$ENDIF});
  end
  else
    Result := V1 - V2;

end;

procedure TSchemataFrame.SchemaPrivCountCallback(Sender: TObject);

var
  ErrorCode: MYX_LIB_ERROR;

begin
  SchemaPrivCount := myx_get_resultset_as_int(TMySQLConn(Sender).MySQL, @ErrorCode);
end;

procedure TSchemataFrame.DropMIClick(Sender: TObject);

var
  NodeData: ^TObject;
  SelectedNodes: TNodeArray;
  I: Integer;
  Names: WideString;
  SchemaListChanged: Boolean;
  EscapedSchemaName: string;
  Question: WideString;
  ParentData: ^TObject;
  SchemaName: WideString;

begin
  SelectedNodes := nil;

  if CatalogVST.SelectedCount > 0 then
  begin
    SelectedNodes := CatalogVST.GetSortedSelection(True);
    Names := '';
    SchemaListChanged := False;

    for I := 0 to High(SelectedNodes) do
    begin
      NodeData := CatalogVST.GetNodeData(SelectedNodes[I]);

      if NodeData^ is TMYX_SCHEMA then
        Names := Names + TMYX_SCHEMA(NodeData^).schema_name
      else
        if NodeData^ is TMYX_SCHEMA_TABLE then
          Names := Names + TMYX_SCHEMA_TABLE(NodeData^).table_name
        else
          if NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE then
            Names := Names + TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).name;

      Names := Names + #13#10;
    end;

    if Length(SelectedNodes) = 1 then
    begin
      // Remove trailing new line. We don't need it here.
      SetLength(Names, Length(Names) - 2);
      Question := _('Are you sure you want to delete the object') + ' "' + Names + '"?';
    end
    else
      Question := _('Are you sure you want to delete these objects') + #13#10#13#10 + Names + '?';

    if ShowModalDialog(_('Delete Objects'), Question + #13#10#13#10 +
      _('Attention: this action cannot be rolled back!'), myx_mtConfirmation,
      _('OK') + #13#10 + _('Cancel')) = 1 then
    begin
      for I := 0 to CatalogVST.SelectedCount-1 do
      begin
        NodeData := CatalogVST.GetNodeData(SelectedNodes[I]);

        // Port: the original used CurrentSchema (the schema of the last clicked node) for every selected
        // table, view and routine; with nodes of several schemata selected it dropped same-named objects
        // in the wrong schema. Take the schema from the node's parent (a schema or one of its groups).
        SchemaName := '';
        if CatalogVST.NodeParent[SelectedNodes[I]] <> nil then
        begin
          ParentData := CatalogVST.GetNodeData(CatalogVST.NodeParent[SelectedNodes[I]]);
          if (ParentData <> nil) and (ParentData^ <> nil) then
            if ParentData^ is TSchemaSubNode then
              SchemaName := TSchemaSubNode(ParentData^).Schema.schema_name
            else
              if ParentData^ is TMYX_SCHEMA then
                SchemaName := TMYX_SCHEMA(ParentData^).schema_name;
        end;

        if NodeData^ is TMYX_SCHEMA then
        begin
          if (CompareText(TMYX_SCHEMA(NodeData^).schema_name,
            'mysql') = 0) then
            ShowModalDialog(_('Cannot Drop MySQL Schema'),
              _('You cannot drop the MySQL schema'),
              myx_mtError, 'OK')
          else
          begin
            SchemaPrivCount := 0;
            FMySQLConnection.ExecuteDirectQuery('SELECT COUNT(*) FROM mysql.db WHERE db='''+escape_string(TMYX_SCHEMA(NodeData^).schema_name)+'''', self.SchemaPrivCountCallback);
            if(SchemaPrivCount > 0) then
            begin
              if (ShowModalDialog(_('Delete Objects'),
                Format(_('Do you want do remove the associated schema privileges?'#13#10#13#10 +
                'Please note that this action cannot be rolled back.'),
                []),
                myx_mtConfirmation, 'Yes'#13#10'No') = 1) then
                begin
                  // Port: escape_string_for_search escapes quotes and backslashes as well as '_' (which the
                  // original replaced by '\_' alone)
                  EscapedSchemaName := escape_string_for_search(TMYX_SCHEMA(NodeData^).schema_name);
                  FMySQLConnection.ExecuteDirect('DELETE FROM mysql.db WHERE db=''' + EscapedSchemaName + '''');
                  FMySQLConnection.ExecuteDirect('FLUSH PRIVILEGES');
                end;
            end;

            //If the user deleted the current default schema, reset it
            if WideSameStr(FMySQLConnection.DefaultSchema, TMYX_SCHEMA(NodeData^).schema_name) then
              FMySQLConnection.DefaultSchema := '';

            FMySQLConnection.ExecuteDirect('/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;');
            FMySQLConnection.ExecuteDirect('DROP DATABASE ' + QuoteIdentifier(TMYX_SCHEMA(NodeData^).schema_name));
            FMySQLConnection.ExecuteDirect('/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;');

            SchemaListChanged := True;
          end;
        end
        else
        if SchemaName <> '' then
        begin
          if NodeData^ is TMYX_SCHEMA_TABLE then
          begin
            if TMYX_SCHEMA_TABLE(NodeData^).table_type = MSTT_BASE_TABLE then
              FMySQLConnection.ExecuteDirect('DROP TABLE ' + QuoteIdentifier(SchemaName) + '.' +
                QuoteIdentifier(TMYX_SCHEMA_TABLE(NodeData^).table_name))
            else
              FMySQLConnection.ExecuteDirect('DROP VIEW ' + QuoteIdentifier(SchemaName) + '.' +
                QuoteIdentifier(TMYX_SCHEMA_TABLE(NodeData^).table_name));

          end
          else
          begin
            if NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE then
            begin
              if TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).sp_type=MSPT_PROCEDURE then
                FMySQLConnection.ExecuteDirect('DROP PROCEDURE ' +
                  QuoteIdentifier(SchemaName) + '.' + QuoteIdentifier(TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).name))
              else
                FMySQLConnection.ExecuteDirect('DROP FUNCTION ' +
                  QuoteIdentifier(SchemaName) + '.' + QuoteIdentifier(TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).name));
            end;
          end;
        end;
      end;

      if SchemaListChanged then
        FMySQLConnection.SchemaListChanged;

      ReloadSchemaTree;
    end;
  end;
end;

procedure TSchemataFrame.EditMIClick(Sender: TObject);

var
  NodeData: ^TObject;

begin
  if (CatalogVST.FocusedNode<>nil) and (CurrentSchema <> nil) then
  begin
    NodeData := CatalogVST.GetNodeData(CatalogVST.FocusedNode);

    if (NodeData<>nil) and (NodeData^<>nil) then
    begin
      if (NodeData^ is TMYX_SCHEMA_TABLE) and
        (TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_BASE_TABLE) then
      begin
        if (Assigned(FEditTable)) then
          FEditTable(self)
        else
        begin
          if (CurrentTable <> nil) then
          begin
            if (CurrentCatalog = nil) then
              EditTable('', CurrentSchema.schema_name, CurrentTable.table_name)
            else
              EditTable(CurrentCatalog.catalog_name, CurrentSchema.schema_name, CurrentTable.table_name);
          end;
        end;
      end
      else
        if (NodeData^ is TMYX_SCHEMA_TABLE) and
          (TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_VIEW) then
        begin
          if (Assigned(FEditView)) then
            if (CurrentCatalog<>nil) then
              FEditView(self, CurrentCatalog.catalog_name, CurrentSchema.schema_name, NodeData^)
            else
              FEditView(self, '', CurrentSchema.schema_name, NodeData^);
        end
        else
          if (NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) then
          begin
            if (Assigned(FEditStoredProcedure)) then
              if (CurrentCatalog<>nil) then
                FEditStoredProcedure(self, CurrentCatalog.catalog_name, CurrentSchema.schema_name, NodeData^)
              else
                FEditStoredProcedure(self, '', CurrentSchema.schema_name, NodeData^);
          end;
    end;
  end;
end;

procedure TSchemataFrame.CreateNewStoredProcedureMIClick(Sender: TObject);
begin
  if (Assigned(FEditStoredProcedure)) and (CurrentSchema<>nil) then
    if (CurrentCatalog<>nil) then
      FEditStoredProcedure(self, CurrentCatalog.catalog_name, CurrentSchema.schema_name, nil)
    else
      FEditStoredProcedure(self, '', CurrentSchema.schema_name, nil);
end;

procedure TSchemataFrame.CreateNewViewMIClick(Sender: TObject);
begin
  if (Assigned(FEditView)) and (CurrentSchema<>nil) then
    if (CurrentCatalog<>nil) then
      FEditView(self, CurrentCatalog.catalog_name, CurrentSchema.schema_name, nil)
    else
      FEditView(self, '', CurrentSchema.schema_name, nil);
end;

procedure TSchemataFrame.RenameMIClick(Sender: TObject);

var
  NodeData: ^TObject;
  NewName: WideString;

begin
  if (CatalogVST.FocusedNode<>nil) and (CurrentSchema <> nil) and
    (FMySQLConnection<>nil) then
  begin
    NodeData := CatalogVST.GetNodeData(CatalogVST.FocusedNode);

    if (NodeData^ is TMYX_SCHEMA) then
    begin
      //
    end
    else
      if ((NodeData^ is TMYX_SCHEMA_TABLE) and
        (TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_BASE_TABLE)) then
      begin
        NewName := TMYX_SCHEMA_TABLE(NodeData^).table_name;

        if ShowModalEditDialog(_('Rename Table'),
          Format(_('Please enter the new name for the table %s.'),
            [TMYX_SCHEMA_TABLE(NodeData^).table_name]),
          myx_mtEdit, _('Rename')+#13#10+_('Cancel'),
          True, _('Name:'), NewName)=1 then
        begin
          FMySQLConnection.ExecuteDirect(Format(
            _('RENAME TABLE `%s`.`%s` TO `%s`.`%s`'),
            [CurrentSchema.schema_name, TMYX_SCHEMA_TABLE(NodeData^).table_name,
            CurrentSchema.schema_name, NewName]));

          ReloadSchemaTree;
        end;
      end
      else
        if ((NodeData^ is TMYX_SCHEMA_TABLE) and
          (TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_VIEW)) then
        begin

        end
        else
          if ((NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) and
            (TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).sp_type=MSPT_PROCEDURE)) then
          begin

          end
          else
            if ((NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) and
              (TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).sp_type=MSPT_FUNCTION)) then
            begin

            end
            else
            begin

            end;
  end;

end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.SearchMIClick(Sender: TObject);

var
  MenuItem: TTntMenuItem;

begin
  MenuItem := TTntMenuItem(Sender);

  if MenuItem <> CustomMI then
  begin
    // Select custom menu items according to main items if the sender is one of them.
    if (MenuItem = SearchAllMI) or (MenuItem = SearchSchemataMI) or (MenuItem = SearchAssetsMI) or
      (MenuItem = SearchColumnsMI) then
    begin
      SchemataSubMI.Checked := (MenuItem = SearchAllMI) or (MenuItem = SearchSchemataMI);
      TableSubMI.Checked := (MenuItem = SearchAllMI) or (MenuItem = SearchAssetsMI);
      ColumnsSubMI.Checked := (MenuItem = SearchAllMI) or (MenuItem = SearchColumnsMI);
      SPSubMI.Checked := (MenuItem = SearchAllMI) or (MenuItem = SearchAssetsMI);
      ViewsSubMI.Checked := (MenuItem = SearchAllMI) or (MenuItem = SearchAssetsMI);
      TriggersSubMI.Checked := (MenuItem = SearchAllMI) or (MenuItem = SearchAssetsMI);
      IndicesSubMI.Checked := (MenuItem = SearchAllMI) or (MenuItem = SearchColumnsMI);
    end
    else
      CustomMI.Checked := True;

    FSearchTargets := [];
    if SchemataSubMI.Checked then
      Include(FSearchTargets, smSchemata);
    if TableSubMI.Checked then
      Include(FSearchTargets, smTables);
    if ColumnsSubMI.Checked then
      Include(FSearchTargets, smColumns);
    if SPSubMI.Checked then
      Include(FSearchTargets, smStoredProcAndFunc);
    if ViewsSubMI.Checked then
      Include(FSearchTargets, smViews);
    if TriggersSubMI.Checked then
      Include(FSearchTargets, smTriggers);
    if IndicesSubMI.Checked then
      Include(FSearchTargets, smIndices);

    SaveOptions;

    PrepareSearch(AdvancedEdit.SearchEd.Text);
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

function TSchemataFrame.GetAssetSQLCreateText: WideString;

var
  NodeData, SchemaNodeData: ^TObject;
  SelectedNodes: TNodeArray;
  I: Integer;
  SQL, Definition, ObjType: WideString;
  SchemaName: WideString;

begin
  SQL := '';
  SelectedNodes := nil;

  if CatalogVST.SelectedCount >0 then
  begin
    SelectedNodes := CatalogVST.GetSortedSelection(True);

    for I := 0 to CatalogVST.SelectedCount-1 do
    begin
      NodeData := CatalogVST.GetNodeData(SelectedNodes[I]);

      if (NodeData^ is TMYX_SCHEMA_TABLE) or (NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) then
      begin
        SchemaNodeData := CatalogVST.GetNodeData(SelectedNodes[I].Parent);
        SchemaName := TMYX_SCHEMA(SchemaNodeData^).schema_name;
      end
      else
        if (NodeData^ is TMYX_SCHEMA_TABLE_COLUMN) then
        begin
          NodeData := CatalogVST.GetNodeData(SelectedNodes[I].Parent);
          SchemaNodeData := CatalogVST.GetNodeData(SelectedNodes[I].Parent.Parent);
          SchemaName := TMYX_SCHEMA(SchemaNodeData^).schema_name;
        end;


      if (NodeData^ is TMYX_SCHEMA) then
        SQL := SQL + myx_dbm_get_create_sql(FMySQLConnection.MySQL, '', TMYX_SCHEMA(NodeData^).schema_name, '',
          MYX_DBM_OT_SCHEMA, 1, '`') + ';' + #13#10 + #13#10
      else
        if (NodeData^ is TMYX_SCHEMA_TABLE) then
        begin
          if TMYX_SCHEMA_TABLE(NodeData^).table_type=MSTT_BASE_TABLE then
          begin
            ObjType := 'TABLE';
            Definition := myx_dbm_get_create_sql(FMySQLConnection.MySQL,
              '', SchemaName, TMYX_SCHEMA_TABLE(NodeData^).table_name,
              MYX_DBM_OT_TABLE, 1, '`');
          end
          else
          begin
            ObjType := 'VIEW';
            Definition := myx_dbm_get_create_sql(FMySQLConnection.MySQL,
              '', SchemaName, TMYX_SCHEMA_TABLE(NodeData^).table_name,
              MYX_DBM_OT_VIEW, 1, '`');
          end;

          SQL := SQL + Format(
            'DROP %s IF EXISTS ' + QC + '%s' + QC + '.' + QC + '%s' + QC + ';'#13#10 + '%s;',
            [ObjType, SchemaName, TMYX_SCHEMA_TABLE(NodeData^).table_name,
            Definition]);
        end
        else
          if (NodeData^ is TMYX_SCHEMA_STORED_PROCEDURE) then
          begin
            if TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).sp_type=MSPT_PROCEDURE then
            begin
              ObjType := 'PROCEDURE';
              Definition := myx_dbm_get_create_sql(FMySQLConnection.MySQL, '', SchemaName,
                TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).name, MYX_DBM_OT_PROCEDURE, 1, '`');
            end
            else
            begin
              ObjType := 'FUNCTION';
              Definition := myx_dbm_get_create_sql(FMySQLConnection.MySQL, '', SchemaName,
                TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).name, MYX_DBM_OT_FUNCTION, 1, '`') + ';' + #13#10 + #13#10;
            end;

            SQL := SQL + Format(
              'DELIMITER $$'#13#10#13#10 + 'DROP %s IF EXISTS ' + QC + '%s' + QC + '.' + QC + '%s' + QC + '$$'#13#10 +
              '%s $$'+#13#10#13#10 + 'DELIMITER ;', [ObjType, SchemaName, TMYX_SCHEMA_STORED_PROCEDURE(NodeData^).name,
                Definition]);
          end;

      if I < CatalogVST.SelectedCount - 1 then
        SQL := SQL + #13#10#13#10;
    end;
  end;

  Result := SQL;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.CopyAssetSQLMIClick(Sender: TObject);

begin
  TntClipboard.AsWideText := GetAssetSQLCreateText;
end;

//----------------------------------------------------------------------------------------------------------------------

function TSchemataFrame.QC: WideString;

begin
  Result := FMySQLConnection.QuoteChar;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.WMTimer(var Msg: TWMTimer);

begin
  case Msg.TimerID of
    SearchTimer:
      begin
        KillTimer(Handle, SearchTimer);
        Application.CancelHint;
        SearchThread := TSearchThread.Create(Self, DoSearch);
        SearchThread.OnTerminate := SearchTerminated;
        SearchThread.Resume;
      end;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.AdvancedEditSearchEdChange(Sender: TObject);

begin
  AdvancedEdit.SearchEdChange(Sender);
  PrepareSearch((Sender as TTntEdit).Text);
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.MenuMeasureItem(Sender: TObject; ACanvas: TCanvas; var Width, Height: Integer);

var
  Size: TSize;
  Item: TTntMenuItem;
  ItemCaption: WideString;

begin
  if Sender is TTntMenuItem then
  begin
    Item := Sender as TTntMenuItem;
    // Port: the LCL's Caption is UTF-8; a PWideChar cast of it would hand the bytes to the W API as UTF-16
    ItemCaption := UTF8Decode(Item.Caption);
    ACanvas.Font := Font;

    if Item.IsLine then
    begin
      Width := 10; // This will actually have no effect, because other entries are much wider.
      Height := 6;
    end
    else
    begin
      GetTextExtentPoint32W(ACanvas.Handle, PWideChar(ItemCaption), Length(ItemCaption), Size);

      // Border around each entry.
      Width := Size.cx + 4;
      Height := Size.cy + 6;
    end;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure TSchemataFrame.MenuDrawItem(Sender: TObject; ACanvas: TCanvas; ARect: TRect; State: TOwnerDrawState);

var
  Item: TTntMenuItem;
  ItemCaption: WideString;

begin
  if Sender is TTntMenuItem then
  begin
    Item := Sender as TTntMenuItem;
    // Port: the LCL's Caption is UTF-8; a PWideChar cast of it would hand the bytes to the W API as UTF-16
    ItemCaption := UTF8Decode(Item.Caption);
    ACanvas.Font := Font;

    if Item.IsLine then
    begin
      // A menu separator.
      ACanvas.Pen.Color := clBtnShadow;
      ACanvas.MoveTo(ARect.Left + 2, (ARect.Bottom + ARect.Top) div 2);
      ACanvas.LineTo(ARect.Right - 2, (ARect.Bottom + ARect.Top) div 2);
    end
    else
    begin
      // Top level items have an invisible parent, so have to check the parent of the parent.
      if Item.Parent.Parent = nil then
      begin
        if [LCLType.odHotLight, LCLType.odSelected] * State <> [] then
          ACanvas.Brush.Color := clHighlight
        else
          ACanvas.Brush.Color := clBtnFace;
      end;
      ACanvas.FillRect(ARect);
      Inc(ARect.Left, 8);
      SetBKMode(ACanvas.Handle, TRANSPARENT);
      {$IFDEF LCLWIN32}Windows.{$ENDIF}DrawTextW(ACanvas.Handle, PWideChar(ItemCaption), Length(ItemCaption), ARect, DT_LEFT + DT_SINGLELINE +
        DT_HIDEPREFIX + DT_VCENTER);
    end;
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

initialization
finalization
  if Assigned(SearchThread) then
    SearchThread.Free;
end.

