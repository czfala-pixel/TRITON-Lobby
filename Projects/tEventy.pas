unit tEventy;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.DateUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.WinXPickers, Vcl.ExtCtrls;

type
  TFormEventy = class(TForm)
    dny: TComboBox;
    ListBox1: TListBox;
    Label1: TLabel;
    Timer1: TTimer;
    TrayIcon1: TTrayIcon;
    procedure dnyChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure ListBox1DblClick(Sender: TObject);
    procedure ListBox1DrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
  private
    { Private declarations }
    FReminders: TStringList;
    function ParseHM(const S: string; out ATime: TTime): Boolean;
    function IsEventActiveNow(DayIndex: Integer; const Line: string): Boolean;
    function IsEventUpcoming(DayIndex: Integer; const Line: string): Boolean;
    function MakeReminderKey(DayIndex: Integer; const Line: string): string;
    procedure ShowBalloonNotification(const ATitle, AText: string);
    procedure CheckReminders;
  public
  end;

var
  FormEventy: TFormEventy;

const
  REMINDER_MINUTES_BEFORE = 5; // Počet minut před začátkem eventu

implementation

{$R *.dfm}

function TFormEventy.ParseHM(const S: string; out ATime: TTime): Boolean;
var
  ColonPos, H, M: Integer;
  HStr, MStr: string;
begin
  Result := False;
  ColonPos := Pos(':', S);
  if ColonPos = 0 then
    Exit;

  HStr := Trim(Copy(S, 1, ColonPos - 1));
  MStr := Trim(Copy(S, ColonPos + 1, Length(S)));

  if TryStrToInt(HStr, H) and TryStrToInt(MStr, M) then
  begin
    if (H >= 0) and (H <= 23) and (M >= 0) and (M <= 59) then
    begin
      ATime := EncodeTime(H, M, 0, 0);
      Result := True;
    end;
  end;
end;

function TFormEventy.IsEventActiveNow(DayIndex: Integer; const Line: string): Boolean;
var
  StartStr, EndStr: string;
  StartTime, EndTime, NowTime: TTime;
begin
  Result := False;

  // Zvýrazňujeme jen když je vybraný aktuální den v týdnu
  if DayIndex <> (DayOfTheWeek(Now) - 1) then
    Exit;

  // Očekávaný formát začátku řádku: "HH:MM - HH:MM    Název..."
  if Length(Line) < 13 then
    Exit;

  StartStr := Trim(Copy(Line, 1, 5));
  EndStr := Trim(Copy(Line, 9, 5));

  if ParseHM(StartStr, StartTime) and ParseHM(EndStr, EndTime) then
  begin
    NowTime := Time;
    Result := (NowTime >= StartTime) and (NowTime <= EndTime);
  end;
end;

function TFormEventy.IsEventUpcoming(DayIndex: Integer; const Line: string): Boolean;
var
  TodayIndex: Integer;
  StartStr: string;
  StartTime: TTime;
begin
  Result := False;
  if Length(Line) < 5 then
    Exit;

  TodayIndex := DayOfTheWeek(Now) - 1;

  // Event v dnešním dni: musí být až v budoucnu
  if DayIndex = TodayIndex then
  begin
    StartStr := Trim(Copy(Line, 1, 5));
    if ParseHM(StartStr, StartTime) then
      Result := Time < StartTime;
  end
  // Event v jiném dni týdne je brán jako nadcházející
  else if DayIndex <> -1 then
    Result := True;
end;

function TFormEventy.MakeReminderKey(DayIndex: Integer; const Line: string): string;
begin
  Result := IntToStr(DayIndex) + '|' + Line;
end;

procedure TFormEventy.ShowBalloonNotification(const ATitle, AText: string);
begin
  // Nastavení ikony z aplikace, pokud není explicitně přiřazená
  if (TrayIcon1.Icon = nil) or TrayIcon1.Icon.Empty then
    TrayIcon1.Icon := Application.Icon;

  TrayIcon1.Visible := True;
  TrayIcon1.BalloonTitle := ATitle;
  TrayIcon1.BalloonHint := AText;
  TrayIcon1.BalloonFlags := bfInfo;
  TrayIcon1.BalloonTimeout := 10000;
  TrayIcon1.ShowBalloonHint;
end;

procedure TFormEventy.CheckReminders;
var
  I, SepPos, DayIdx, TodayIdx: Integer;
  Key, Line, StartStr, EndStr, EventName: string;
  StartTime, EndTime, NotifyTime, NowTime: TTime;
  TriggeredEvents: TStringList;
begin
  if (FReminders = nil) or (FReminders.Count = 0) then
    Exit;

  TodayIdx := DayOfTheWeek(Now) - 1;
  NowTime := Time;
  TriggeredEvents := TStringList.Create;
  try
    for I := FReminders.Count - 1 downto 0 do
    begin
      Key := FReminders[I];
      SepPos := Pos('|', Key);
      if SepPos = 0 then
        Continue;

      DayIdx := StrToIntDef(Copy(Key, 1, SepPos - 1), -1);
      Line := Copy(Key, SepPos + 1, Length(Key));

      // Kontrolujeme pouze eventy pro dnešní den
      if DayIdx <> TodayIdx then
        Continue;

      if Length(Line) < 13 then
        Continue;

      StartStr := Trim(Copy(Line, 1, 5));
      EndStr := Trim(Copy(Line, 9, 5));

      if ParseHM(StartStr, StartTime) and ParseHM(EndStr, EndTime) then
      begin
        // Výpočet času pro notifikaci (o REMINDER_MINUTES_BEFORE minut dříve)
        NotifyTime := StartTime - (REMINDER_MINUTES_BEFORE / MinsPerDay);
        if NotifyTime < 0 then
          NotifyTime := 0;

        // Pokud nastal čas připomínky (mezi 5 minutami před začátkem a koncem eventu)
        if (NowTime >= NotifyTime) and (NowTime <= EndTime) then
        begin
          EventName := Trim(Copy(Line, 14, Length(Line)));
          if NowTime < StartTime then
            TriggeredEvents.Add(StartStr + ' - ' + EventName + ' (za méně než ' + IntToStr(REMINDER_MINUTES_BEFORE) + ' min)')
          else
            TriggeredEvents.Add(StartStr + ' - ' + EventName + ' (právě začal!)');

          FReminders.Delete(I);
        end
        // Pokud už event stihl skončit (např. PC bylo uspané), tiše připomínku odstraníme
        else if NowTime > EndTime then
          FReminders.Delete(I);
      end;
    end;

    if TriggeredEvents.Count > 0 then
    begin
      ListBox1.Invalidate;
      MessageBeep(MB_ICONINFORMATION);
      ShowBalloonNotification('TRITON Eventy – Připomínka', Trim(TriggeredEvents.Text));
    end;
  finally
    TriggeredEvents.Free;
  end;
end;

procedure TFormEventy.FormCreate(Sender: TObject);
begin
  FReminders := TStringList.Create;
  FReminders.Duplicates := dupIgnore;
  FReminders.Sorted := True;

  if (TrayIcon1.Icon = nil) or TrayIcon1.Icon.Empty then
    TrayIcon1.Icon := Application.Icon;

  if dny.Items.Count = 0 then
  begin
    dny.Items.Add('Pondělí');
    dny.Items.Add('Úterý');
    dny.Items.Add('Středa');
    dny.Items.Add('Čtvrtek');
    dny.Items.Add('Pátek');
    dny.Items.Add('Sobota');
    dny.Items.Add('Neděle');
  end;

  dny.ItemIndex := DayOfTheWeek(Now) - 1;
  if dny.ItemIndex <> -1 then
    dnyChange(Sender);
end;

procedure TFormEventy.FormDestroy(Sender: TObject);
begin
  TrayIcon1.Visible := False;
  FReminders.Free;
end;

procedure TFormEventy.dnyChange(Sender: TObject);
begin
  ListBox1.Items.BeginUpdate;
  try
    ListBox1.Items.Clear;

    case dny.ItemIndex of
      0: // Pondělí
        begin
          ListBox1.Items.Add('09:30 - 10:00    Dvojnásobný drop z bossů');
          ListBox1.Items.Add('10:00 - 10:30    Dvojnásobný drop z meteorů');
          ListBox1.Items.Add('10:30 - 11:00    Zlepšené točení horních bonusů');
          ListBox1.Items.Add('17:30 - 17:45    Dvojnásobný lov ryb');
          ListBox1.Items.Add('17:45 - 18:00    Dvojnásobný drop z těžění rudy');
          ListBox1.Items.Add('18:00 - 18:30    Týmová gladiator aréna (120-169)');
          ListBox1.Items.Add('18:30 - 19:30    Dvojnásobný drop z dungeonů');
          ListBox1.Items.Add('19:30 - 20:00    Cechovní aréna (120-169)');
          ListBox1.Items.Add('20:00 - 20:30    Týmová gladiator aréna (56-89)');
          ListBox1.Items.Add('21:00 - 21:30    Shuffle gladiator aréna (15+)');
          ListBox1.Items.Add('22:00 - 22:30    Gladiator aréna (170+)');
          ListBox1.Items.Add('23:00 - 23:15    Zlepšené točení run');
          ListBox1.Items.Add('23:30 - 23:59    Dvojnásobný drop z bossů');
        end;

      1: // Úterý
        begin
          ListBox1.Items.Add('09:30 - 10:00    Dvojnásobný drop z meteorů');
          ListBox1.Items.Add('10:00 - 10:30    Dvojnásobný drop z bossů');
          ListBox1.Items.Add('10:30 - 10:45    Dvojnásobný lov ryb');
          ListBox1.Items.Add('10:45 - 11:00    Dvojnásobný drop z těžění rudy');
          ListBox1.Items.Add('17:30 - 17:45    Dvojnásobný počet bodů do titulů');
          ListBox1.Items.Add('17:45 - 18:00    Zlepšené točení run');
          ListBox1.Items.Add('18:00 - 18:30    Dvojnásobný drop z těžění rudy');
          ListBox1.Items.Add('18:30 - 19:00    Dvojnásobný drop z bossů');
          ListBox1.Items.Add('19:00 - 19:30    Dvojnásobný drop z meteorů');
          ListBox1.Items.Add('19:30 - 20:00    Gladiator aréna (56-89)');
          ListBox1.Items.Add('20:00 - 20:30    Mirror cechovní aréna (15+)');
          ListBox1.Items.Add('20:30 - 21:00    Cechovní aréna (15-55)');
          ListBox1.Items.Add('22:00 - 22:30    Gladiator aréna (15-55)');
          ListBox1.Items.Add('23:30 - 23:59    Dvojnásobný drop z meteorů');
        end;

      2: // Středa
        begin
          ListBox1.Items.Add('09:30 - 10:30    Dvojnásobný zisk zkušeností');
          ListBox1.Items.Add('10:30 - 10:45    Dvojnásobný počet bodů do titulů');
          ListBox1.Items.Add('10:45 - 11:00    Zlepšené točení run');
          ListBox1.Items.Add('17:30 - 18:00    Drop zlatých pokladnic');
          ListBox1.Items.Add('18:00 - 18:30    Týmová gladiator aréna (90-119)');
          ListBox1.Items.Add('18:30 - 19:30    Dvojnásobný zisk bodů z knih misí');
          ListBox1.Items.Add('19:30 - 20:00    Cechovní aréna (90-119)');
          ListBox1.Items.Add('20:00 - 20:30    Týmová gladiator aréna (15-55)');
          ListBox1.Items.Add('21:00 - 21:30    Shuffle gladiator aréna (15+)');
          ListBox1.Items.Add('22:00 - 22:30    Gladiator aréna (120-169)');
          ListBox1.Items.Add('23:30 - 23:59    Dvojnásobný zisk zkušeností');
        end;

      3: // Čtvrtek
        begin
          ListBox1.Items.Add('09:30 - 10:30    Dvojnásobný drop z dungeonů');
          ListBox1.Items.Add('10:30 - 11:00    Drop zlatých pokladnic');
          ListBox1.Items.Add('17:30 - 17:45    Dvojnásobný lov ryb');
          ListBox1.Items.Add('17:45 - 18:30    Dvojnásobný drop z těžění rudy');
          ListBox1.Items.Add('18:30 - 19:00    Dvojnásobný drop z meteorů');
          ListBox1.Items.Add('19:00 - 19:30    Dvojnásobný drop z bossů');
          ListBox1.Items.Add('19:30 - 20:00    Gladiator aréna (170+)');
          ListBox1.Items.Add('20:00 - 20:30    Mirror gladiator aréna (15+)');
          ListBox1.Items.Add('22:00 - 22:30    Gladiator aréna (90-119)');
          ListBox1.Items.Add('23:00 - 23:15    Zlepšené točení run');
          ListBox1.Items.Add('23:30 - 23:59    Dvojnásobný drop z dungeonů');
        end;

      4: // Pátek
        begin
          ListBox1.Items.Add('09:30 - 10:00    Dvojnásobný drop z meteorů');
          ListBox1.Items.Add('10:00 - 10:30    Dvojnásobný drop z bossů');
          ListBox1.Items.Add('10:30 - 10:45    Dvojnásobný lov ryb');
          ListBox1.Items.Add('10:45 - 11:00    Dvojnásobný drop z těžění rudy');
          ListBox1.Items.Add('17:30 - 17:45    Dvojnásobný počet bodů do titulů');
          ListBox1.Items.Add('17:45 - 18:00    Zlepšené točení run');
          ListBox1.Items.Add('18:00 - 18:30    Týmová gladiator aréna (170+)');
          ListBox1.Items.Add('18:30 - 19:30    Dvojnásobný drop z dungeonů');
          ListBox1.Items.Add('19:30 - 20:00    Cechovní aréna (170+)');
          ListBox1.Items.Add('20:00 - 20:30    Mirror gladiator aréna (15+)');
          ListBox1.Items.Add('22:00 - 22:30    Gladiator aréna (15-55)');
          ListBox1.Items.Add('23:30 - 23:59    Dvojnásobný drop z meteorů');
        end;

      5: // Sobota
        begin
          ListBox1.Items.Add('09:30 - 10:30    Dvojnásobný zisk bodů z knih misí');
          ListBox1.Items.Add('10:30 - 10:45    Dvojnásobný počet bodů do titulů');
          ListBox1.Items.Add('10:45 - 11:00    Zlepšené točení run');
          ListBox1.Items.Add('17:30 - 17:45    Dvojnásobný lov ryb');
          ListBox1.Items.Add('17:45 - 18:00    Dvojnásobný drop z těžění rudy');
          ListBox1.Items.Add('18:00 - 18:30    Mirror gladiator aréna (15+)');
          ListBox1.Items.Add('18:30 - 19:00    Dvojnásobný drop z bossů');
          ListBox1.Items.Add('19:00 - 19:30    Dvojnásobný drop z meteorů');
          ListBox1.Items.Add('19:30 - 20:00    Gladiator aréna (90-119)');
          ListBox1.Items.Add('20:00 - 20:30    Týmová gladiator aréna (15-55)');
          ListBox1.Items.Add('20:30 - 21:00    Cechovní aréna (15-55)');
          ListBox1.Items.Add('22:00 - 22:30    Gladiator aréna (120-169)');
          ListBox1.Items.Add('23:30 - 23:59    Dvojnásobný drop z bossů');
        end;

      6: // Neděle
        begin
          ListBox1.Items.Add('09:30 - 10:30    Dvojnásobný drop z dungeonů');
          ListBox1.Items.Add('10:30 - 10:45    Dvojnásobný lov ryb');
          ListBox1.Items.Add('10:45 - 11:00    Dvojnásobný drop z těžění rudy');
          ListBox1.Items.Add('17:30 - 18:00    Zlepšené točení horních bonusů');
          ListBox1.Items.Add('18:00 - 18:30    Týmová gladiator aréna (15-55)');
          ListBox1.Items.Add('18:30 - 19:30    Dvojnásobný zisk zkušeností');
          ListBox1.Items.Add('19:30 - 20:00    Cechovní aréna (56-89)');
          ListBox1.Items.Add('20:00 - 20:30    Mirror cechovní aréna (15+)');
          ListBox1.Items.Add('21:00 - 21:30    Shuffle gladiator aréna (15+)');
          ListBox1.Items.Add('22:00 - 22:30    Gladiator aréna (56-89)');
          ListBox1.Items.Add('23:30 - 23:59    Dvojnásobný drop z dungeonů');
        end;
    end;
  finally
    ListBox1.Items.EndUpdate;
  end;

  ListBox1.Invalidate;
end;

procedure TFormEventy.ListBox1DblClick(Sender: TObject);
var
  Idx, RemIdx: Integer;
  Line, Key: string;
begin
  Idx := ListBox1.ItemIndex;
  if (Idx < 0) or (dny.ItemIndex < 0) then
    Exit;

  Line := ListBox1.Items[Idx];
  Key := MakeReminderKey(dny.ItemIndex, Line);

  RemIdx := FReminders.IndexOf(Key);
  if RemIdx >= 0 then
  begin
    FReminders.Delete(RemIdx);
    ListBox1.Invalidate;
    Exit;
  end;

  if not IsEventUpcoming(dny.ItemIndex, Line) then
  begin
    ShowBalloonNotification('TRITON Eventy', 'Připomínku lze nastavit pouze na nadcházející event.');
    Exit;
  end;

  FReminders.Add(Key);
  ListBox1.Invalidate;
end;

procedure TFormEventy.Timer1Timer(Sender: TObject);
begin
  // Pokud se změnil den (např. o půlnoci), přepneme na aktuální den
  if dny.ItemIndex <> (DayOfTheWeek(Now) - 1) then
  begin
    dny.ItemIndex := DayOfTheWeek(Now) - 1;
    dnyChange(Sender);
  end
  else
    ListBox1.Invalidate;

  CheckReminders;
end;


procedure TFormEventy.ListBox1DrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  LB: TListBox;
  LineText, Key: string;
  ActiveNow, HasReminder: Boolean;
begin
  LB := Control as TListBox;
  LineText := LB.Items[Index];
  ActiveNow := IsEventActiveNow(dny.ItemIndex, LineText);

  Key := MakeReminderKey(dny.ItemIndex, LineText);
  HasReminder := (FReminders <> nil) and (FReminders.IndexOf(Key) >= 0);

  if ActiveNow then
  begin
    LB.Canvas.Brush.Color := $00D5F5E3; // jemně zelené pozadí
    LB.Canvas.Font.Color := $001E8449;  // tmavě zelený text
    LB.Canvas.Font.Style := [fsBold];
    LineText := LineText + '   [PRÁVĚ PROBÍHÁ]';
  end
  else if HasReminder then
  begin
    LB.Canvas.Brush.Color := $00CCFFFF; // jemně žluté pozadí
    LB.Canvas.Font.Color := $00006699;  // tmavě hnědý/zlatý text
    LB.Canvas.Font.Style := [fsBold];
    LineText := LineText + '   [PŘIPOMÍNKA -' + IntToStr(REMINDER_MINUTES_BEFORE) + 'm]';
  end
  else if odSelected in State then
  begin
    LB.Canvas.Brush.Color := clHighlight;
    LB.Canvas.Font.Color := clHighlightText;
    LB.Canvas.Font.Style := [];
  end
  else
  begin
    LB.Canvas.Brush.Color := LB.Color;
    LB.Canvas.Font.Color := LB.Font.Color;
    LB.Canvas.Font.Style := [];
  end;

  LB.Canvas.FillRect(Rect);
  LB.Canvas.TextRect(Rect, Rect.Left + 6, Rect.Top + 3, LineText);
end;

end.
