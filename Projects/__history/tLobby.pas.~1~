unit tLobby;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI,
  System.SysUtils, System.Variants, System.Classes, System.UITypes, System.JSON, System.Net.HttpClient, System.Net.HttpClientComponent, System.IOUtils, System.Net.URLClient, System.Hash,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.AppEvnts, Vcl.Menus,
  tDochazka, tHerbareni, tEventy, tVylepsovani, tElementy, tBug, tMakro;

const
  WM_RESTORE_LOBBY = WM_USER + 101;

type
  TLobbyForm = class(TForm)
    btnDochazka: TButton;
    btnHerbareni: TButton;
    btnEventy: TButton;
    Panel1: TPanel;
    btnAktualizovat: TButton;
    lblUpdateStatus: TLabel;
    pbUpdate: TProgressBar;
    btnHelper: TButton;
    btnOsvicenstvi: TButton;
    btnVylepsovani: TButton;
    btnElementy: TButton;
    btnMazel: TButton;
    btnBugReport: TButton;
    Timer1: TTimer;
    TrayIcon1: TTrayIcon;
    PopupMenu1: TPopupMenu;
    ApplicationEvents1: TApplicationEvents;
    miOtevrit: TMenuItem;
    miUkoncit: TMenuItem;
    miMazel: TMenuItem;
    btnMakro: TButton;

    procedure btnDochazkaClick(Sender: TObject);
    procedure btnHerbareniClick(Sender: TObject);
    procedure btnEventyClick(Sender: TObject);
    procedure btnAktualizovatClick(Sender: TObject);
    procedure btnHelperClick(Sender: TObject);
    procedure btnOsvicenstviClick(Sender: TObject);
    procedure btnVylepsovaniClick(Sender: TObject);
    procedure btnBugReportClick(Sender: TObject);
    procedure ApplicationEvents1Minimize(Sender: TObject);
    procedure TrayIcon1DblClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure btnMazelClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure btnElementyClick(Sender: TObject);
    procedure miOtevritClick(Sender: TObject);
    procedure miUkoncitClick(Sender: TObject);
    procedure miMazelClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnMakroClick(Sender: TObject);

  private
    SekundMazel: Integer;
    FForceClose: Boolean;
    function FormatujCasHHMMSS(Sekund: Integer): string;
    procedure OpenUrl(const AUrl: string);
    procedure HideToTray;
    procedure RestoreFromTray;
    procedure WMRestoreLobby(var Msg: TMessage); message WM_RESTORE_LOBBY;
  public

  end;

var
  LobbyForm: TLobbyForm;

implementation

{$R *.dfm}

function IsValidPEExecutable(const AFileName: string; MinSizeBytes: Int64 = 1024): Boolean;
var
  FS: TFileStream;
  Header: array[0..1] of Byte;
begin
  Result := False;
  if not FileExists(AFileName) then
    Exit;

  FS := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyWrite);
  try
    if FS.Size < MinSizeBytes then
      Exit;

    if FS.Read(Header[0], SizeOf(Header)) <> SizeOf(Header) then
      Exit;

    // Platný spustitelný soubor MS-DOS / PE začíná znaky 'MZ' ($4D, $5A)
    Result := (Header[0] = $4D) and (Header[1] = $5A);
  finally
    FS.Free;
  end;
end;

procedure ReplaceAndRestartLobby(const DownloadedExe: string; ShowWindow: Boolean = True);
var
  TargetExe, BatFile, BatContent: string;
  ShowCmd: Integer;
begin
  TargetExe := ParamStr(0);
  BatFile := TPath.Combine(TPath.GetTempPath, 'LobbyRestart.bat');

  BatContent :=
    '@echo off' + sLineBreak +
    'title Aktualizace TRITON Lobby' + sLineBreak +
    'echo Cekam na ukonceni Lobby...' + sLineBreak +
    'timeout /t 2 /nobreak >nul' + sLineBreak +
    'set /a tries=0' + sLineBreak +
    ':retry' + sLineBreak +
    'set /a tries+=1' + sLineBreak +
    'echo Prepisuji soubor (pokus %tries%/20)...' + sLineBreak +
    'copy /y "' + DownloadedExe + '" "' + TargetExe + '" >nul 2>&1' + sLineBreak +
    'if errorlevel 1 (' + sLineBreak +
    '  if %tries% lss 20 (' + sLineBreak +
    '    timeout /t 1 /nobreak >nul' + sLineBreak +
    '    goto retry' + sLineBreak +
    '  ) else (' + sLineBreak +
    '    echo.' + sLineBreak +
    '    echo CHYBA: Nepodarilo se prepsat soubor "' + TargetExe + '".' + sLineBreak +
    '    pause' + sLineBreak +
    '    goto cleanup' + sLineBreak +
    '  )' + sLineBreak +
    ')' + sLineBreak +
    'echo Spoustim novou verzi...' + sLineBreak +
    'start "" "' + TargetExe + '"' + sLineBreak +
    ':cleanup' + sLineBreak +
    'del /f /q "' + DownloadedExe + '" >nul 2>&1' + sLineBreak +
    '(goto) 2>nul & del /f /q "%~f0"' + sLineBreak;

  TFile.WriteAllText(BatFile, BatContent, TEncoding.Default);

  if ShowWindow then
    ShowCmd := SW_SHOWNORMAL
  else
    ShowCmd := SW_HIDE;

  if ShellExecute(0, 'open', PChar(BatFile), nil, PChar(TPath.GetTempPath), ShowCmd) <= 32 then
    raise Exception.Create('Nepodařilo se spustit skript pro dokončení aktualizace.');

  Halt(0);
end;


procedure TLobbyForm.btnAktualizovatClick(Sender: TObject);
const
  CURRENT_APP_VERSION = '4.2.1.0';
  UPDATE_JSON_URL = 'https://github.com/czfala-pixel/TRITON-Lobby/releases/download/Lobby2/update.json';
var
  Http: TNetHTTPClient;
  Resp: IHTTPResponse;
  JsonVal: TJSONValue;
  Obj: TJSONObject;
  RemoteVer, DownloadUrl, TempFile, UrlWithCacheBust: string;
  FileStream: TFileStream;
  ReadyToRestart: Boolean;
begin
  ReadyToRestart := False;
  TempFile := '';
  btnAktualizovat.Enabled := False;

  if Assigned(lblUpdateStatus) then
    lblUpdateStatus.Caption := 'Kontroluji aktualizaci...';
  if Assigned(pbUpdate) then
  begin
    pbUpdate.Position := 0;
    pbUpdate.Visible := True;
  end;
  Application.ProcessMessages;

  try
    try
      Http := TNetHTTPClient.Create(nil);
      try
        Http.HandleRedirects := True;
        Http.UserAgent := 'TRITON-Lobby-Updater/1.0';
        Http.ConnectionTimeout := 10000;
        Http.ResponseTimeout := 30000;

        if Pos('?', UPDATE_JSON_URL) > 0 then
          UrlWithCacheBust := UPDATE_JSON_URL + '&t=' + IntToStr(GetTickCount)
        else
          UrlWithCacheBust := UPDATE_JSON_URL + '?t=' + IntToStr(GetTickCount);

        Resp := Http.Get(UrlWithCacheBust);
        if (Resp = nil) or (Resp.StatusCode <> 200) then
          raise Exception.CreateFmt('Nepodařilo se stáhnout update.json (HTTP %d).', [Resp.StatusCode]);

        JsonVal := TJSONObject.ParseJSONValue(Resp.ContentAsString(TEncoding.UTF8));
        try
          if not (JsonVal is TJSONObject) then
            raise Exception.Create('Neplatný formát update.json.');

          Obj := TJSONObject(JsonVal);
          RemoteVer := Trim(Obj.GetValue<string>('version', ''));
          DownloadUrl := Trim(Obj.GetValue<string>('url', ''));

          if RemoteVer = '' then
            raise Exception.Create('V update.json chybí "version".');

          if RemoteVer = CURRENT_APP_VERSION then
          begin
            if Assigned(lblUpdateStatus) then
              lblUpdateStatus.Caption := 'Aplikace je aktuální (' + CURRENT_APP_VERSION + ').';
            ShowMessage('Aplikace je aktuální.');
            Exit;
          end;

          if DownloadUrl = '' then
            raise Exception.Create('V update.json chybí "url".');

          if Assigned(lblUpdateStatus) then
            lblUpdateStatus.Caption := 'Stahuji verzi ' + RemoteVer + '...';
          Application.ProcessMessages;

          TempFile := TPath.Combine(TPath.GetTempPath, 'LobbyUpdate_' + RemoteVer + '.exe');
          if FileExists(TempFile) then
            DeleteFile(PChar(TempFile));

          FileStream := TFileStream.Create(TempFile, fmCreate);
          try
            Resp := Http.Get(DownloadUrl, FileStream);
          finally
            FileStream.Free;
          end;

          if (Resp = nil) or (Resp.StatusCode <> 200) or not FileExists(TempFile) then
          begin
            if FileExists(TempFile) then
              DeleteFile(PChar(TempFile));
            if Resp <> nil then
              raise Exception.CreateFmt('Stahování aktualizace selhalo (HTTP %d).', [Resp.StatusCode])
            else
              raise Exception.Create('Stahování aktualizace selhalo.');
          end;

          if not IsValidPEExecutable(TempFile, 4096) then
          begin
            DeleteFile(PChar(TempFile));
            raise Exception.Create(
              'Stažený soubor není platný .exe (zkontroluj URL v update.json nebo antivir).'
            );
          end;

          ReadyToRestart := True;
        finally
          JsonVal.Free;
        end;
      finally
        Http.Free;
      end;

      if ReadyToRestart then
      begin
        if Assigned(lblUpdateStatus) then
          lblUpdateStatus.Caption := 'Instaluji aktualizaci...';
        if Assigned(pbUpdate) then
          pbUpdate.Position := 100;
        Application.ProcessMessages;

        ReplaceAndRestartLobby(TempFile, True);
      end;
    except
      on E: Exception do
      begin
        if Assigned(lblUpdateStatus) then
          lblUpdateStatus.Caption := 'Chyba aktualizace.';
        ShowMessage('Aktualizace selhala: ' + E.Message);
      end;
    end;
  finally
    btnAktualizovat.Enabled := True;
  end;
end;


procedure TLobbyForm.FormCreate(Sender: TObject);
begin
  TrayIcon1.Icon.Assign(Application.Icon);
  TrayIcon1.PopupMenu := PopupMenu1;
  if TrayIcon1.Hint = '' then
    TrayIcon1.Hint := 'TRITON Lobby';
end;

procedure TLobbyForm.HideToTray;
var
  I: Integer;
begin
  // Pojistka, kdyby nebyl v .dfm připojený OnCreate
  if TrayIcon1.Icon.Empty then
    TrayIcon1.Icon.Assign(Application.Icon);
  if TrayIcon1.PopupMenu = nil then
    TrayIcon1.PopupMenu := PopupMenu1;

  TrayIcon1.Visible := True;

  for I := 0 to Screen.FormCount - 1 do
  begin
    if Screen.Forms[I].Visible then
    begin
      Screen.Forms[I].Tag := 1;
      Screen.Forms[I].Hide;
    end
    else
      Screen.Forms[I].Tag := 0;
  end;
end;

procedure TLobbyForm.miMazelClick(Sender: TObject);
begin
  btnMazelClick(Sender);
end;

procedure TLobbyForm.miOtevritClick(Sender: TObject);
begin
  RestoreFromTray;
end;

procedure TLobbyForm.miUkoncitClick(Sender: TObject);
begin
  FForceClose := True;
  TrayIcon1.Visible := False;
  Close;
end;

procedure TLobbyForm.RestoreFromTray;
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount - 1 do
  begin
    if Screen.Forms[I].Tag = 1 then
    begin
      Screen.Forms[I].Show;
      Screen.Forms[I].WindowState := wsNormal;
      Screen.Forms[I].Tag := 0;
    end;
  end;

  TrayIcon1.Visible := False;
  Application.Restore;
  Application.BringToFront;
  SetForegroundWindow(Handle);
end;

procedure TLobbyForm.WMRestoreLobby(var Msg: TMessage);
begin
  RestoreFromTray;
end;

procedure TLobbyForm.TrayIcon1DblClick(Sender: TObject);
begin
  RestoreFromTray;
end;

procedure TLobbyForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if FForceClose then
  begin
    CanClose := True;
    TrayIcon1.Visible := False;
    Exit;
  end;

  if MessageDlg('Chcete nechat běžet na pozadí?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    CanClose := False;
    HideToTray;
  end
  else
  begin
    CanClose := True;
    TrayIcon1.Visible := False;
  end;
end;

procedure TLobbyForm.ApplicationEvents1Minimize(Sender: TObject);
begin
  HideToTray;
end;

procedure TLobbyForm.btnElementyClick(Sender: TObject);
begin
  ElementyForm.Show;
  ElementyForm.BringToFront;
end;

procedure TLobbyForm.btnBugReportClick(Sender: TObject);
begin
  FormBug.OpenBugReport;
end;

procedure TLobbyForm.btnDochazkaClick(Sender: TObject);
begin
  Form1.Show;
  Form1.BringToFront;
end;

procedure TLobbyForm.btnEventyClick(Sender: TObject);
begin
  FormEventy.Show;
  FormEventy.BringToFront;
end;

procedure TLobbyForm.btnHerbareniClick(Sender: TObject);
begin
  SecondaryForm.Show;
  SecondaryForm.BringToFront;
end;

function TLobbyForm.FormatujCasHHMMSS(Sekund: Integer): string;
var
  Hodin, Minuty, Sekundy: Integer;
begin
  Hodin := Sekund div 3600;
  Minuty := (Sekund mod 3600) div 60;
  Sekundy := Sekund mod 60;
  Result := Format('%.2d:%.2d:%.2d', [Hodin, Minuty, Sekundy]);
end;

procedure TLobbyForm.btnMakroClick(Sender: TObject);
begin
  FormMakro.Show;
  FormMakro.BringToFront;
end;

procedure TLobbyForm.btnMazelClick(Sender: TObject);
var
  CasStr: string;
begin
  SekundMazel := 2 * 3600; // 2 hodiny = 7200 sekund
  CasStr := FormatujCasHHMMSS(SekundMazel);
  btnMazel.Caption := CasStr;
  TrayIcon1.Hint := 'TRITON Lobby' + sLineBreak + 'Krmení mazlíčka: ' + CasStr;
  miMazel.Caption := 'Resetovat krmení (' + CasStr + ')';
  Timer1.Enabled := True;
end;

procedure TLobbyForm.Timer1Timer(Sender: TObject);
var
  CasStr: string;
begin
  if SekundMazel > 0 then
  begin
    Dec(SekundMazel);
    CasStr := FormatujCasHHMMSS(SekundMazel);
    btnMazel.Caption := CasStr;
    TrayIcon1.Hint := 'TRITON Lobby' + sLineBreak + 'Krmení mazlíčka: ' + CasStr;
    miMazel.Caption := 'Resetovat krmení (' + CasStr + ')';

    if SekundMazel = 0 then
    begin
      Timer1.Enabled := False;
      btnMazel.Caption := 'Krmení mazlíčka';
      TrayIcon1.Hint := 'TRITON Lobby';
      miMazel.Caption := 'Krmení mazlíčka';

      MessageBeep(MB_ICONINFORMATION);
      TThread.CreateAnonymousThread(
        procedure
        begin
          MessageBox(0, 'Nakrm svého mazlíčka!', 'Krmení mazlíčka',
            MB_OK or MB_ICONINFORMATION or MB_TOPMOST or MB_SETFOREGROUND);
        end
      ).Start;
    end;
  end;
end;

procedure TLobbyForm.OpenUrl(const AUrl: string);
var
  CleanUrl: string;
begin
  CleanUrl := Trim(AUrl);
  if CleanUrl = '' then
    Exit;

  if (not CleanUrl.StartsWith('http://', True)) and
     (not CleanUrl.StartsWith('https://', True)) then
    CleanUrl := 'https://' + CleanUrl;

  if ShellExecute(Handle, 'open', PChar(CleanUrl), nil, nil, SW_SHOWNORMAL) <= 32 then
    ShowMessage('Nepodařilo se otevřít adresu: ' + CleanUrl);
end;

procedure TLobbyForm.btnHelperClick(Sender: TObject);
begin
  OpenUrl('https://docs.google.com/spreadsheets/d/1mdnjowAJxLNGDx-habAXJ2iylFDcnLQa1HkoCkDiNwg/edit?gid=0#gid=0');
end;

procedure TLobbyForm.btnOsvicenstviClick(Sender: TObject);
begin
  OpenUrl('https://docs.google.com/document/d/1afPbFuS__nOqGtFhC083u6rACrxQP9raEN7OBCRNXk4/edit?tab=t.0');
end;

procedure TLobbyForm.btnVylepsovaniClick(Sender: TObject);
begin
  frmVylepsovani.Show;
  frmVylepsovani.BringToFront;
end;

end.
