unit tMakro;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls,
  System.Math, System.IniFiles, System.DateUtils;

const
  HOTKEY_START_ID = 1001;
  HOTKEY_STOP_ID  = 1002;

type
  TFormMakro = class(TForm)
    pnlTop: TPanel;
    lblTitle: TLabel;
    gbAkce: TGroupBox;
    rbPravyKlik: TRadioButton;
    rbLevyKlik: TRadioButton;
    rbKlavesa: TRadioButton;
    cbKlavesa: TComboBox;
    gbNastaveni: TGroupBox;
    lblInterval: TLabel;
    lblMs1: TLabel;
    lblHoldTime: TLabel;
    lblMs2: TLabel;
    lblStartDelay: TLabel;
    lblSec: TLabel;
    lblPocet: TLabel;
    edtInterval: TEdit;
    edtHoldTime: TEdit;
    edtStartDelay: TEdit;
    edtMaxPocet: TEdit;
    chkHumanizer: TCheckBox;
    btnPreset200: TButton;
    pnlStatus: TPanel;
    lblStav: TLabel;
    lblPocitadlo: TLabel;
    btnToggle: TButton;
    TimerMakro: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure AkceChanged(Sender: TObject);
    procedure btnPreset200Click(Sender: TObject);
    procedure btnToggleClick(Sender: TObject);
    procedure TimerMakroTimer(Sender: TObject);
  private
    FRunning: Boolean;
    FCount: Integer;
    FMaxCount: Integer;
    FStartAtTime: TDateTime;
    procedure WMHotKey(var Msg: TWMHotKey); message WM_HOTKEY;
    procedure StartMakro;
    procedure StopMakro(ADokonceno: Boolean = False);
    procedure ProvedAkci;
    procedure SendMouseClick(ARightButton: Boolean; AHoldMs: Integer);
    procedure SendKeyPress(AVKey: Word; AHoldMs: Integer);
    function GetSelectedVirtualKey: Word;
    procedure UpdateStatusUI;
    function GetIniPath: string;
    procedure LoadSettings;
    procedure SaveSettings;
  public
    { Public declarations }
  end;

var
  FormMakro: TFormMakro;

implementation

{$R *.dfm}

procedure TFormMakro.FormCreate(Sender: TObject);
begin
  Randomize;
  FRunning := False;
  FCount := 0;
  FStartAtTime := 0;

  LoadSettings;
  AkceChanged(nil);

  RegisterHotKey(Handle, HOTKEY_START_ID, 0, VK_F9);
  RegisterHotKey(Handle, HOTKEY_STOP_ID, 0, VK_F10);

  UpdateStatusUI;
end;

procedure TFormMakro.FormDestroy(Sender: TObject);
begin
  StopMakro;
  SaveSettings;
  UnregisterHotKey(Handle, HOTKEY_START_ID);
  UnregisterHotKey(Handle, HOTKEY_STOP_ID);
end;

function TFormMakro.GetIniPath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'makro.ini';
end;

procedure TFormMakro.WMHotKey(var Msg: TWMHotKey);
begin
  case Msg.HotKey of
    HOTKEY_START_ID:
      if not FRunning then
        StartMakro;
    HOTKEY_STOP_ID:
      if FRunning then
        StopMakro(False);
  end;
end;

procedure TFormMakro.AkceChanged(Sender: TObject);
begin
  cbKlavesa.Enabled := rbKlavesa.Checked;
end;

procedure TFormMakro.btnPreset200Click(Sender: TObject);
begin
  edtMaxPocet.Text := '200';
  UpdateStatusUI;
end;

procedure TFormMakro.btnToggleClick(Sender: TObject);
begin
  if FRunning then
    StopMakro(False)
  else
    StartMakro;
end;

procedure TFormMakro.StartMakro;
var
  StartDelaySec: Integer;
begin
  FMaxCount := StrToIntDef(edtMaxPocet.Text, 0);
  FCount := 0;
  FRunning := True;

  StartDelaySec := StrToIntDef(edtStartDelay.Text, 0);
  if StartDelaySec > 0 then
  begin
    FStartAtTime := IncSecond(Now, StartDelaySec);
    TimerMakro.Interval := 100; // Kontrola odpočtu před startem
  end
  else
  begin
    FStartAtTime := 0;
    TimerMakro.Interval := Max(20, StrToIntDef(edtInterval.Text, 120));
  end;

  TimerMakro.Enabled := True;
  UpdateStatusUI;
end;

procedure TFormMakro.StopMakro(ADokonceno: Boolean);
begin
  TimerMakro.Enabled := False;
  FRunning := False;
  FStartAtTime := 0;
  UpdateStatusUI;

  if ADokonceno then
    Beep;
end;

procedure TFormMakro.UpdateStatusUI;
var
  MaxStr: string;
  ZbyvaSec: Integer;
begin
  FMaxCount := StrToIntDef(edtMaxPocet.Text, 0);
  if FMaxCount > 0 then
    MaxStr := IntToStr(FMaxCount)
  else
    MaxStr := '∞';

  lblPocitadlo.Caption := Format('Provedeno akcí: %d / %s', [FCount, MaxStr]);

  if FRunning then
  begin
    if (FStartAtTime > 0) and (Now < FStartAtTime) then
    begin
      ZbyvaSec := SecondsBetween(Now, FStartAtTime) + 1;
      lblStav.Caption := Format('START ZA: %d s (F10 Zrušit)', [ZbyvaSec]);
      lblStav.Font.Color := $0032A8FF; // Oranžová
    end
    else
    begin
      lblStav.Caption := 'STAV: BĚŽÍ (F10 / ESC Stop)';
      lblStav.Font.Color := $0055FF55; // Zelená
    end;
    btnToggle.Caption := 'STOP (F10)';
  end
  else
  begin
    lblStav.Caption := 'STAV: ZASTAVENO';
    lblStav.Font.Color := $006666FF; // Červená
    btnToggle.Caption := 'START (F9)';
  end;
end;

procedure TFormMakro.TimerMakroTimer(Sender: TObject);
var
  BaseInterval, Deviation: Integer;
begin
  if not FRunning then
    Exit;

  // Nouzová brzda přes ESC
  if (GetAsyncKeyState(VK_ESCAPE) and $8000) <> 0 then
  begin
    StopMakro(False);
    Exit;
  end;

  // Čekání na úvodní prodlevu před spuštěním
  if (FStartAtTime > 0) and (Now < FStartAtTime) then
  begin
    UpdateStatusUI;
    Exit;
  end;
  FStartAtTime := 0;

  ProvedAkci;
  Inc(FCount);
  UpdateStatusUI;

  if (FMaxCount > 0) and (FCount >= FMaxCount) then
  begin
    StopMakro(True);
    Exit;
  end;

  // Nastavení prodlevy před dalším kliknutím/stisknutím
  BaseInterval := Max(20, StrToIntDef(edtInterval.Text, 120));
  if chkHumanizer.Checked then
  begin
    Deviation := Round(BaseInterval * 0.25);
    TimerMakro.Interval := Max(20, BaseInterval + Random(Deviation * 2 + 1) - Deviation);
  end
  else
    TimerMakro.Interval := BaseInterval;
end;

procedure TFormMakro.ProvedAkci;
var
  HoldMs: Integer;
begin
  HoldMs := EnsureRange(StrToIntDef(edtHoldTime.Text, 25), 1, 500);

  if rbPravyKlik.Checked then
    SendMouseClick(True, HoldMs)
  else if rbLevyKlik.Checked then
    SendMouseClick(False, HoldMs)
  else if rbKlavesa.Checked then
    SendKeyPress(GetSelectedVirtualKey, HoldMs);
end;

procedure TFormMakro.SendMouseClick(ARightButton: Boolean; AHoldMs: Integer);
var
  InputDown, InputUp: TInput;
begin
  ZeroMemory(@InputDown, SizeOf(TInput));
  ZeroMemory(@InputUp, SizeOf(TInput));

  InputDown.Itype := INPUT_MOUSE;
  InputUp.Itype   := INPUT_MOUSE;

  if ARightButton then
  begin
    InputDown.mi.dwFlags := MOUSEEVENTF_RIGHTDOWN;
    InputUp.mi.dwFlags   := MOUSEEVENTF_RIGHTUP;
  end
  else
  begin
    InputDown.mi.dwFlags := MOUSEEVENTF_LEFTDOWN;
    InputUp.mi.dwFlags   := MOUSEEVENTF_LEFTUP;
  end;

  SendInput(1, InputDown, SizeOf(TInput));
  if AHoldMs > 0 then
    Sleep(AHoldMs);
  SendInput(1, InputUp, SizeOf(TInput));
end;

procedure TFormMakro.SendKeyPress(AVKey: Word; AHoldMs: Integer);
var
  InputDown, InputUp: TInput;
  ScanCode: Word;
begin
  ZeroMemory(@InputDown, SizeOf(TInput));
  ZeroMemory(@InputUp, SizeOf(TInput));
  ScanCode := MapVirtualKey(AVKey, MAPVK_VK_TO_VSC);

  InputDown.Itype := INPUT_KEYBOARD;
  InputDown.ki.wVk := AVKey;
  InputDown.ki.wScan := ScanCode;
  InputDown.ki.dwFlags := KEYEVENTF_SCANCODE;

  InputUp.Itype := INPUT_KEYBOARD;
  InputUp.ki.wVk := AVKey;
  InputUp.ki.wScan := ScanCode;
  InputUp.ki.dwFlags := KEYEVENTF_SCANCODE or KEYEVENTF_KEYUP;

  SendInput(1, InputDown, SizeOf(TInput));
  if AHoldMs > 0 then
    Sleep(AHoldMs);
  SendInput(1, InputUp, SizeOf(TInput));
end;

function TFormMakro.GetSelectedVirtualKey: Word;
begin
  case cbKlavesa.ItemIndex of
    0: Result := VK_F1;
    1: Result := VK_F2;
    2: Result := VK_F3;
    3: Result := VK_F4;
    4: Result := Ord('1');
    5: Result := Ord('2');
    6: Result := Ord('3');
    7: Result := Ord('4');
    8: Result := VK_SPACE;
  else
    Result := VK_F1;
  end;
end;

procedure TFormMakro.LoadSettings;
var
  Ini: TIniFile;
  AkceTyp: Integer;
begin
  Ini := TIniFile.Create(GetIniPath);
  try
    AkceTyp := Ini.ReadInteger('Makro', 'AkceTyp', 0);
    rbPravyKlik.Checked := (AkceTyp = 0);
    rbLevyKlik.Checked  := (AkceTyp = 1);
    rbKlavesa.Checked   := (AkceTyp = 2);

    cbKlavesa.ItemIndex := Ini.ReadInteger('Makro', 'KlavesaIndex', 0);
    edtInterval.Text    := Ini.ReadString('Makro', 'IntervalMs', '120');
    edtHoldTime.Text    := Ini.ReadString('Makro', 'HoldTimeMs', '25');
    edtStartDelay.Text  := Ini.ReadString('Makro', 'StartDelaySec', '2');
    edtMaxPocet.Text    := Ini.ReadString('Makro', 'MaxPocet', '200');
    chkHumanizer.Checked := Ini.ReadBool('Makro', 'Humanizer', True);
  finally
    Ini.Free;
  end;
end;

procedure TFormMakro.SaveSettings;
var
  Ini: TIniFile;
  AkceTyp: Integer;
begin
  Ini := TIniFile.Create(GetIniPath);
  try
    if rbLevyKlik.Checked then
      AkceTyp := 1
    else if rbKlavesa.Checked then
      AkceTyp := 2
    else
      AkceTyp := 0;

    Ini.WriteInteger('Makro', 'AkceTyp', AkceTyp);
    Ini.WriteInteger('Makro', 'KlavesaIndex', cbKlavesa.ItemIndex);
    Ini.WriteString('Makro', 'IntervalMs', edtInterval.Text);
    Ini.WriteString('Makro', 'HoldTimeMs', edtHoldTime.Text);
    Ini.WriteString('Makro', 'StartDelaySec', edtStartDelay.Text);
    Ini.WriteString('Makro', 'MaxPocet', edtMaxPocet.Text);
    Ini.WriteBool('Makro', 'Humanizer', chkHumanizer.Checked);
  finally
    Ini.Free;
  end;
end;

end.
