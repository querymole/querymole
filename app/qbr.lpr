{ SPDX-License-Identifier: GPL-2.0-or-later }
program qbr;

{$mode delphi}

{$R res/mysqlcommon.res}
{$R res/mysqlqb.res}
{$R res/qbr.res}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF} // thread support on Unix; must come first
  QtPlatform,   // Port: must come before Interfaces (Qt6 only)
  Interfaces, Classes, Forms, SysUtils, AppPaths, {$IFDEF LCLWIN32}Windows{$ELSE}{$IFDEF MSWINDOWS}Windows, {$ENDIF}LCLIntf, LCLType, WinAliases, Types{$ENDIF}, Messages, OptionsEditor, ExtCtrls, Controls,
  TntClasses, TntStdCtrls, TntCheckLst, TntExtCtrls, TntForms, TntComCtrls, TntButtons, TntGrids,
  TntMenus, TntActnList, TntDialogs, TntRegistry, TntSysUtils, TntSystem, TntClipBrd,
  gnugettext, PNGImage, PNGTools, ResSelfTest, AuxFuncs, Options, MyxError, AuxApplicationFuncs,
  MySQLConnection, QueryCancel, LibSSH, OpenSSLCrypto, PuttyKey, PageantPipe, SSHTunnel, SSHConnect, SSHConnectUI, SSHTunnelDialog, ConnectionTest, ConnectToInstance, CommonFuncs, About, DevTools,
  CommonTypes, MySQLCommonFuncs, AppInstanceMgmt, TextSearch, AdvancedEdit, TabHeader,
  QueryBrowserOptionPages, ApplicationDataModule,
  Sections, InstanceSections, Toolbar, RegExTextImporter, ColorTypes, ColorTools,
  UCEShared, UCEHighlighter, UniCodeEditor, UCEEditorKeyCommands, UniCodeConsole,
  StringContainers, UCESQLHighlighter, MySQLResultSet, MySQLResultSetFieldViewer, MySQLResultSetControls, EditorTableVTEdit, EditorTableVTFKEdit, EditorTable, SQLErrorGrid, SchemataTreeView, SchemaSelection, EmbeddedWB, LexicalTools, SqlCmdPanel, ScriptPanel, TableDrag, QueryBrowser, UpdateCheck, ScriptSelfTest, Main, DevMenuSmoke{$IF NOT DEFINED(MSWINDOWS) OR DEFINED(LCLQT6)}, QtStyle, AppFonts, Math{$IFEND};

{$IFNDEF MSWINDOWS}
procedure xmlInitParser; cdecl; external 'xml2';
{$ENDIF}

var
  {$IFNDEF MSWINDOWS}SavedFPUMask: TFPUExceptionMask;{$ENDIF}
  I: Integer;
  ExeDir: String;
  Res: Integer;
  StartWithoutConnection: Boolean;
  ShotFile: String;
  K, J, P: Integer;
  PageList: TStringList;
  Dlg: TForm;

procedure LogUnhandled(E: Exception);
var
  I: Integer;
begin
  // GUI program without console: write the problem next to the executable instead of
  // showing a modal error dialog that would block automated runs
  with TStringList.Create do
  try
    Add(E.ClassName + ': ' + E.Message);
    Add(BackTraceStrFunc(ExceptAddr));
    for I := 0 to ExceptFrameCount - 1 do
      Add(BackTraceStrFunc(ExceptFrames[I]));
    SaveToFile(ChangeFileExt(ParamStr(0), '.error.txt'));
  finally
    Free;
  end;
end;

type
  TExceptionLogger = class
    procedure Handle(Sender: TObject; E: Exception);
  end;

procedure TExceptionLogger.Handle(Sender: TObject; E: Exception);
begin
  LogUnhandled(E);
  Halt(3);                      // do not sit in a modal error dialog
end;

type
  TMsgCounter = class
    Counts: array[0..2047] of Integer;
    Old: TWndMethod;
    procedure Hook(var Msg: TMessage);
  end;

procedure TMsgCounter.Hook(var Msg: TMessage);
begin
  if Msg.Msg < 2048 then
    Inc(Counts[Msg.Msg]);
  Old(Msg);
end;

type
  // developer mode: modal dialogs block, so a timer photographs and closes the active one
  TModalShooter = class
    FileName: String;
    Timer: TTimer;
    procedure Fire(Sender: TObject);
  end;

procedure TModalShooter.Fire(Sender: TObject);
var
  M: Integer;
begin
  Timer.Enabled := False;
  if (Screen.ActiveForm <> nil) and (Screen.ActiveForm <> Application.MainForm) then
  begin
    // where the dialog and the main window are, for checks with several monitors
    with TStringList.Create do
    try
      Add(Format('dialog=%d,%d monitor=%d', [Screen.ActiveForm.Left, Screen.ActiveForm.Top,
        Screen.ActiveForm.Monitor.MonitorNum]));
      Add(Format('main=%d,%d monitor=%d', [Application.MainForm.Left, Application.MainForm.Top,
        Application.MainForm.Monitor.MonitorNum]));
      Add(Format('monitors=%d', [Screen.MonitorCount]));
      for M := 0 to Screen.MonitorCount - 1 do
        with Screen.Monitors[M].BoundsRect do
          Add(Format('monitor %d: %d,%d-%d,%d', [M, Left, Top, Right, Bottom]));
      SaveToFile(ChangeFileExt(FileName, '.txt'));
    finally
      Free;
    end;
    CaptureWindowToPng(Screen.ActiveForm, FileName);
    // QBR_MODAL_ANSWER=<modal result> answers the dialog (and the ones after it) instead of cancelling it,
    // e.g. 1 for the first button of ShowModalDialog
    if SysUtils.GetEnvironmentVariable('QBR_MODAL_ANSWER') <> '' then
    begin
      Screen.ActiveForm.ModalResult := StrToIntDef(SysUtils.GetEnvironmentVariable('QBR_MODAL_ANSWER'), mrCancel);
      Timer.Enabled := True;
    end
    else
      Screen.ActiveForm.ModalResult := mrCancel;
  end
  else
    Timer.Enabled := True;
end;

var
  Shooter: TModalShooter;
  Logger: TExceptionLogger;
  Counter: TMsgCounter;

begin
  {$IFNDEF MSWINDOWS}
  // Port: FPC leaves the FPU traps armed, and libxml2 2.9 (RHEL 9, Ubuntu 22.04, Debian 12) computes NaN and
  // infinity as 0.0/0.0 and 1.0/0.0 in xmlInitParser, which then raises EInvalidOp/EZeroDivide inside the library.
  // Initialising it once with the traps masked leaves the Pascal code's float semantics as they are.
  SavedFPUMask := GetExceptionMask;
  SetExceptionMask(SavedFPUMask + [exInvalidOp, exZeroDivide]);
  try
    xmlInitParser;
  finally
    SetExceptionMask(SavedFPUMask);
  end;
  {$ENDIF}
  // before anything else: Velopack handles the install/update/uninstall launches here (ADR-0018)
  StartupVelopack;

  Logger := TExceptionLogger.Create;
  Application.OnException := Logger.Handle;
  try
  if (ParamCount = 2) and (ParamStr(1) = '--selftest-resources') then
  begin
    Application.Initialize;
    RunResourceSelfTest(ParamStr(2));
    Exit;
  end;

  // Create common options (as the original program file does)
  MYXCommonOptions := TMYXCommonOptions.Create('query-browser');
  MYXCommonOptionProvider := MYXCommonOptions;

  // Bind to our own text domains instead of the default one
  ExeDir := RuntimeDir;   // Port: AppPaths (macOS bundle, ADR-0059)
  {$IFDEF DARWIN}UseBundledClientPlugins;{$ENDIF}
  bindtextdomain('query-browser', ExeDir + 'locale');
  bindtextdomain('mysql-gui-common', ExeDir + 'locale');
  textdomain('query-browser');

  MYXCommonOptions.LoadOptions;
  if MYXCommonOptions.Language <> '-' then
    UseLanguage(MYXCommonOptions.Language);

  Application.Title := RevivalProductName;
  {$IFNDEF LCLWIN32}AddBundledTahoma;{$ENDIF}   // Port: see unit AppFonts
  Application.Initialize;
  {$IF NOT DEFINED(MSWINDOWS) OR DEFINED(LCLQT6)}UseFusionStyle; AddBundledTahomaToQt;{$IFEND}   // Port: see units QtStyle, AppFonts (Qt6 only)
  InitGlobalVars;

  Trace('options loaded, command line checked; ppi=' + IntToStr(Screen.PixelsPerInch));
  CheckCommonCommandlineParameter;
  Trace('user=' + MYXCommonOptions.ConnectionUsername + ' host=' + MYXCommonOptions.ConnectionHost);

  // developer modes
  for I := 1 to ParamCount - 1 do
    if ParamStr(I) = '--shot-connect' then
    begin
      RunConnectDialogScreenshot(ParamStr(I + 1));
      Exit;
    end
    else if ParamStr(I) = '--shot-options' then
    begin
      RunOptionsScreenshot(ParamStr(I + 1));
      Exit;
    end
    else if ParamStr(I) = '--shot-ssh' then
    begin
      RunSSHDialogScreenshot(ParamStr(I + 1));
      Exit;
    end
    else if ParamStr(I) = '--shot-update-question' then
    begin
      ApplicationDM := TApplicationDM.Create(nil);
      ApplicationDM.LoadOptions;
      ShotUpdateQuestion(ParamStr(I + 1));
      Exit;
    end
    else if ParamStr(I) = '--selftest-dialog' then
    begin
      RunDialogConnectSelftest(ParamStr(I + 1));
      Exit;
    end
    else if ParamStr(I) = '--selftest-connect' then
    begin
      RunConnectSelftest(ParamStr(I + 1));
      Exit;
    end
    else if (ParamStr(I) = '--selftest-test-connection') and (I + 2 <= ParamCount) then
    begin
      RunTestConnectionSelftest(ParamStr(I + 1), ParamStr(I + 2));
      Exit;
    end
    else if ParamStr(I) = '--selftest-script' then
    begin
      ApplicationDM := TApplicationDM.Create(nil);
      ApplicationDM.LoadOptions;
      RunScriptSelftest(ParamStr(I + 1));
      Exit;
    end
    else if ParamStr(I) = '--selftest-update' then
    begin
      RunUpdateSelftest(ParamStr(I + 1));
      Exit;
    end;

  // normal start, as the original program file
  ApplicationDM := TApplicationDM.Create(nil);
  ApplicationDM.LoadOptions;
  ApplicationDM.CheckCommandlineParameter;

  Application.CreateForm(TMainForm, MainForm);
  Trace('main form created');
  if ApplicationDM.Options.StartScriptFile <> '' then
    Res := 1
  else
  begin
    StartWithoutConnection := False;
    for I := 1 to ParamCount do
      if ParamStr(I) = '--start-disconnected' then   // developer mode: as if Cancel was clicked
        StartWithoutConnection := True;
    if StartWithoutConnection then
      Res := 0
    else
      Res := MainForm.MySQLConn.ConnectToServer(True, True, True);
    // started by File > New Instance Connection: Cancel ends this program, there is a window already
    for I := 1 to ParamCount do
      if (ParamStr(I) = '--new-instance') and (Res <> 1) then
      begin
        Trace('new instance cancelled');
        Application.Terminate;
        Halt(0);
      end;
  end;
  Trace('connect result ' + IntToStr(Res));

  // revival: Cancel (or Skip, or a failed connect) opens the program without a connection instead of ending it;
  // File > Connect connects later, and Help > Check for Updates works without a server (ADR-0052)
  if (Res = 1) or not Application.Terminated then
  begin
    // The instance list only feeds the Window menu: failing to create it must never end the program
    Trace('registering the instance');
    try
      RegisterApplication(Application, MainForm.MySQLConn.GetConnectionCaption(False));
    except
      on E: Exception do
        Trace('instance registration failed: ' + E.ClassName + ': ' + E.Message);
    end;
    Trace('instance registered');
    try
    MainForm.PrepareGUI;
    {$IF NOT DEFINED(MSWINDOWS) OR DEFINED(LCLQT6)}AdjustMenuBar(MainForm);{$IFEND}   // Port: see unit QtStyle (Qt6 only)
    Trace('gui prepared');
    ShotFile := '';
    for I := 1 to ParamCount - 1 do
      if ParamStr(I) = '--shot-main' then
        ShotFile := ParamStr(I + 1);
    if ShotFile <> '' then
    begin
      // developer mode: let the window settle, write a screenshot and quit
      Trace('shot: show');
      MainForm.Show;
      for I := 1 to ParamCount do
        if ParamStr(I) = '--connect-later' then
        begin
          // started with --start-disconnected: a picture without a connection, then File > Reconnect, which connects
          // with -u/-p/-h/-P (ADR-0052); the main screenshot shows the window after that
          for K := 1 to 20 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          CaptureWindowToPng(MainForm, ChangeFileExt(ShotFile, '') + '_disconnected.png');
          MainForm.ReconnectMIClick(nil);
          for K := 1 to 60 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
        end;
      for I := 1 to ParamCount - 1 do
        if ParamStr(I) = '--expand' then
        begin
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevExpandSchema(StrToIntDef(ParamStr(I + 1), 0));
          for K := 1 to 60 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevDump;
        end;
      for I := 1 to ParamCount - 5 do
        if ParamStr(I) = '--stop-and-edit' then
        begin
          // --stop-and-edit <schema index> <table index> <ms> <addition> <report file>
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevStopAndEdit(
            StrToIntDef(ParamStr(I + 1), 0), StrToIntDef(ParamStr(I + 2), 0), StrToIntDef(ParamStr(I + 3), 500),
            ParamStr(I + 4), ParamStr(I + 5));
        end;
      for I := 1 to ParamCount - 2 do
        if ParamStr(I) = '--stress-schemata' then
        begin
          // --stress-schemata <seconds> <report file>
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevStressSchemata(
            StrToIntDef(ParamStr(I + 1), 30), ParamStr(I + 2));
        end;
      for I := 1 to ParamCount - 1 do
        if ParamStr(I) = '--script' then
        begin
          // --script "<sql separated by |>" <breakline or -1>
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevScript(
            UTF8Decode(StringReplace(ParamStr(I + 1), '|', #13#10, [rfReplaceAll])), StrToIntDef(ParamStr(I + 2), -1), True);
          for K := 1 to 40 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
        end;
      for I := 1 to ParamCount - 1 do
        if ParamStr(I) = '--type' then
        begin
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevType(ParamStr(I + 1));
          for K := 1 to 20 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevExecute;
          for K := 1 to 40 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
        end;
      for I := 1 to ParamCount - 1 do
        if ParamStr(I) = '--mouse-test' then
        begin
          // posts WM_MOUSEMOVE to our own main window over several areas and reports paint-related messages
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          Counter := TMsgCounter.Create;
          Counter.Old := MainForm.WindowProc;
          MainForm.WindowProc := Counter.Hook;
          with TStringList.Create do
          try
            for J := 0 to 4 do
            begin
              FillChar(Counter.Counts, SizeOf(Counter.Counts), 0);
              for K := 1 to 100 do
              begin
                PostMessage(MainForm.Handle, $0200, 0, ((70 + J * 150) shl 16) or (60 + K * 5 + J * 100));
                Application.ProcessMessages;
                MainForm.DevIdle;
              end;
              Add(Format('area %d: paint=%d ncpaint=%d erase=%d mousemove=%d setcursor=%d timer=%d',
                [J, Counter.Counts[$000F], Counter.Counts[$0085], Counter.Counts[$0014], Counter.Counts[$0200],
                 Counter.Counts[$0020], Counter.Counts[$0113]]));
            end;
            SaveToFile('mousetest.txt');
          finally
            Free;
          end;
        end;
      for I := 1 to ParamCount - 1 do
        if ParamStr(I) = '--help-page' then
        begin
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          Trace('help: start');
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevHelp(UTF8Decode(ParamStr(I + 1)));
          Trace('help: returned');
          for K := 1 to 40 do begin Application.ProcessMessages; CheckSynchronize; MainForm.DevIdle; Sleep(50); end;
        end;
      for I := 1 to ParamCount - 1 do
        if (ParamStr(I) = '--upper-tab') or (ParamStr(I) = '--lower-tab') then
        begin
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevTab(
            ParamStr(I) = '--upper-tab', StrToIntDef(ParamStr(I + 1), 0));
          for K := 1 to 20 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
        end;
      for I := 1 to ParamCount - 1 do
        if ParamStr(I) = '--dblclick-table' then
        begin
          // --dblclick-table <schema index> <table index>
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevDblClickTable(
            StrToIntDef(ParamStr(I + 1), 0), StrToIntDef(ParamStr(I + 2), 0), (I + 3 <= ParamCount) and (ParamStr(I + 3) = 'drop'));
          for K := 1 to 60 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
        end;
      for I := 1 to ParamCount - 1 do
        if ParamStr(I) = '--sql' then
        begin
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevSetText(UTF8Decode(ParamStr(I + 1)));
          for K := 1 to 20 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevExecute;
          for K := 1 to 60 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevDump;
        end;
      for I := 1 to ParamCount - 2 do
        if ParamStr(I) = '--watch-connection' then
        begin
          // --watch-connection <seconds> <report file>; after --sql, so it also watches a running query
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevWatchConnection(
            StrToIntDef(ParamStr(I + 1), 60), ParamStr(I + 2));
        end;
      for I := 1 to 40 do
      begin
        Application.ProcessMessages;
        CheckSynchronize;
        Sleep(50);
      end;
      for I := 1 to ParamCount - 1 do
        if ParamStr(I) = '--cmd' then
        begin
          if (I + 3 <= ParamCount) and (ParamStr(I + 2) = '--modal-shot') then
          begin
            Shooter := TModalShooter.Create;
            Shooter.FileName := ParamStr(I + 3);
            Shooter.Timer := TTimer.Create(nil);
            Shooter.Timer.Interval := 1500;
            Shooter.Timer.OnTimer := Shooter.Fire;
          end;
          // runs after --sql/--type; repeatable only once per run
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevCommand(ParamStr(I + 1));
          if (I + 2 <= ParamCount) and (Copy(ParamStr(I + 2), 1, 5) = 'then:') then
          begin
            for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
            TQueryBrowserForm(MainForm.SectionControls.CurrentSidebarSection.SectionForm).DevCommand(Copy(ParamStr(I + 2), 6, MaxInt));
          end;
          for K := 1 to 60 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
        end;
      for I := 1 to ParamCount - 2 do
        if ParamStr(I) = '--dialog' then
        begin
          // --dialog textsearch|optionpages|regex|schemasel <png file>
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          Dlg := nil;
          if ParamStr(I + 1) = 'textsearch' then
            Dlg := TTextSearchForm.Create(MainForm, MYXCommonOptionProvider)
          else if Copy(ParamStr(I + 1), 1, 11) = 'optionpages' then
            Dlg := TOptionsForm.Create(MainForm, TQueryBrowserOptionPagesForm.Create(MainForm))
          else if ParamStr(I + 1) = 'regex' then
            Dlg := TRegExTextImporterForm.Create(MainForm)
          else if ParamStr(I + 1) = 'schemasel' then
            Dlg := TSchemaSelectionForm.Create(MainForm, MainForm.MySQLConn)
          else if (ParamStr(I + 1) = 'about') or (ParamStr(I + 1) = 'credits') then
          begin
            Dlg := CreateAboutForm(RevivalProductName, AboutVersionText, AboutCreditsText);
            if ParamStr(I + 1) = 'credits' then
              TAboutForm(Dlg).CreditsBtn.Click;      // the handler set by CreateAboutForm, not the form's own
          end;
          if Dlg <> nil then
          begin
            Dlg.Show;
            for K := 1 to 20 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
            CaptureWindowToPng(Dlg, ParamStr(I + 2));
            // optionpages:N,... also photographs those pages (<png base>_N.png)
            if (Dlg is TOptionsForm) and (Length(ParamStr(I + 1)) > 12) then
            begin
              PageList := TStringList.Create;
              PageList.CommaText := Copy(ParamStr(I + 1), 13, MaxInt);
              for P := 0 to PageList.Count - 1 do
              begin
                TOptionsForm(Dlg).ShowOptionPage(StrToIntDef(PageList[P], 0));
                for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
                CaptureWindowToPng(Dlg, ChangeFileExt(ParamStr(I + 2), '') + '_' + PageList[P] + '.png');
              end;
              PageList.Free;
            end;
            Dlg.Close;
          end;
        end;
      for I := 1 to ParamCount - 2 do
        if ParamStr(I) = '--menu-smoke' then
        begin
          // --menu-smoke list|run <report file>; runs after the other steps (e.g. --sql)
          for K := 1 to 10 do begin Application.ProcessMessages; CheckSynchronize; Sleep(50); end;
          RunMenuSmoke(ParamStr(I + 1), ParamStr(I + 2));
        end;
      Trace('shot: capture');
      CaptureWindowToPng(MainForm, ShotFile);
      Trace('shot: done');
      Exit;
    end;
    ScheduleStartupUpdateCheck;   // revival: asks once, then checks quietly if allowed (ADR-0052)
    Application.Run;
    finally
      UnregisterApplication(Application);
    end;
  end;
  except
    on E: Exception do
      LogUnhandled(E);
  end;
end.
