program Lobby;

{$R *.dres}

uses
  Winapi.Windows,
  Winapi.Messages,
  Vcl.Forms,
  tLobby in 'tLobby.pas' {LobbyForm},
  tDochazka in 'tDochazka.pas' {Form1},
  tEventy in 'tEventy.pas' {FormEventy},
  tHerbareni in 'tHerbareni.pas' {SecondaryForm},
  Vcl.Themes,
  Vcl.Styles,
  tVylepsovani in 'tVylepsovani.pas' {frmVylepsovani},
  tBug in 'tBug.pas' {FormBug},
  tElementy in 'tElementy.pas' {ElementyForm},
  tRuny in 'tRuny.pas' {Form2},
  tMakro in 'tMakro.pas' {Form3},
  tOsvicenstvi in 'tOsvicenstvi.pas' {OsvForm};

{$R *.res}

const
  APP_MUTEX_NAME = 'Global\TRITON_Lobby_SingleInstance_Mutex';
  WM_RESTORE_LOBBY = WM_USER + 101;

var
  MutexHandle: THandle;
  ExistingWnd: HWND;

begin
  // Kontrola, zda aplikace už nebìží (napø. na pozadí v trayi)
  MutexHandle := CreateMutex(nil, True, APP_MUTEX_NAME);
  if (MutexHandle <> 0) and (GetLastError = ERROR_ALREADY_EXISTS) then
  begin
    ExistingWnd := FindWindow('TLobbyForm', nil);
    if ExistingWnd <> 0 then
      PostMessage(ExistingWnd, WM_RESTORE_LOBBY, 0, 0);

    CloseHandle(MutexHandle);
    Exit;
  end;

  try
    Application.Initialize;
    Application.MainFormOnTaskbar := True;
    Application.Title := 'Lobby';
    TStyleManager.TrySetStyle('Aqua Light Slate');
    Application.CreateForm(TLobbyForm, LobbyForm);
  Application.CreateForm(TForm1, Form1);
  Application.CreateForm(TFormEventy, FormEventy);
  Application.CreateForm(TSecondaryForm, SecondaryForm);
  Application.CreateForm(TfrmVylepsovani, frmVylepsovani);
  Application.CreateForm(TFormBug, FormBug);
  Application.CreateForm(TElementyForm, ElementyForm);
  Application.CreateForm(TfRuny, fRuny);
  Application.CreateForm(TFormMakro, FormMakro);
  Application.CreateForm(TOsvForm, OsvForm);
  Application.OnException := FormBug.HandleApplicationException;
    Application.Run;
  finally
    if MutexHandle <> 0 then
      CloseHandle(MutexHandle);
  end;
end.
