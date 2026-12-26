// SPDX-License-Identifier: GPL-2.0-or-later
unit GlobalHotKeys;

// Qt6 on Windows: the form's Handle is a Qt object, not a window, so system wide hot keys (ADR-0022) need a window of
// their own. WM_HOTKEY arriving there is handed to the target's message method, as the Win32 widgetset does it.

{$mode delphi}

interface

{$IFDEF MSWINDOWS}
uses
  Windows;

// a hidden message window for RegisterHotKey; free it with DestroyHotKeyWindow
function CreateHotKeyWindow(Target: TObject): Windows.HWND;
procedure DestroyHotKeyWindow(var Window: Windows.HWND);
{$ENDIF}

implementation

{$IFDEF MSWINDOWS}
uses
  Forms;

const
  WindowClassName = 'QueryMoleHotKeys';
  MessageOnlyParent = Windows.HWND(-3);   // HWND_MESSAGE, missing in FPC's Windows unit

type
  // the layout TObject.Dispatch and message methods expect
  THotKeyMessage = record
    Msg: UINT;
    wParam: WPARAM;
    lParam: LPARAM;
    Result: LRESULT;
  end;

function HotKeyWindowProc(Window: Windows.HWND; Msg: UINT; wParam: WPARAM; lParam: LPARAM): LRESULT; stdcall;
var
  Target: TObject;
  Message: THotKeyMessage;
begin
  Target := TObject(Pointer(GetWindowLongPtr(Window, GWLP_USERDATA)));
  if (Msg = WM_HOTKEY) and (Target <> nil) then
  begin
    Message.Msg := Msg;
    Message.wParam := wParam;
    Message.lParam := lParam;
    Message.Result := 0;
    try
      Target.Dispatch(Message);
    except
      // an exception must not leave a window procedure
      Application.HandleException(Target);
    end;
    Exit(Message.Result);
  end;
  Result := DefWindowProc(Window, Msg, wParam, lParam);
end;

function CreateHotKeyWindow(Target: TObject): Windows.HWND;
var
  WindowClass: TWndClassA;
begin
  FillChar(WindowClass, SizeOf(WindowClass), 0);
  WindowClass.lpfnWndProc := @HotKeyWindowProc;
  WindowClass.hInstance := HInstance;
  WindowClass.lpszClassName := WindowClassName;
  Windows.RegisterClassA(WindowClass);   // fails when already registered, which is fine

  Result := CreateWindowExA(0, WindowClassName, nil, 0, 0, 0, 0, 0, MessageOnlyParent, 0, HInstance, nil);
  if Result <> 0 then
    SetWindowLongPtr(Result, GWLP_USERDATA, LONG_PTR(Pointer(Target)));
end;

procedure DestroyHotKeyWindow(var Window: Windows.HWND);
begin
  if Window <> 0 then
  begin
    SetWindowLongPtr(Window, GWLP_USERDATA, 0);
    Windows.DestroyWindow(Window);
    Window := 0;
  end;
end;
{$ENDIF}

end.
