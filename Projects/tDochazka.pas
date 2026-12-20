unit tDochazka;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Grids, Vcl.StdCtrls, System.hash,
  Vcl.ExtCtrls, System.JSON, System.Net.HttpClient, System.Net.URLClient, System.UITypes,
  System.Net.HttpClientComponent, Vcl.Clipbrd, System.DateUtils, System.Generics.Collections;

type
  TForm1 = class(TForm)
    PanelTop: TPanel;
    PanelBottom: TPanel;
    GridDochazka: TStringGrid;
    lblTyden: TLabel;
    cbTydny: TComboBox;
    btnNovyTyden: TButton;
    btnSync: TButton;
    chkAutoSync: TCheckBox;
    btnOdemknout: TButton;
    lblRezim: TLabel;
    btnDiscord: TButton;
    edtNovyClen: TEdit;
    btnPridatClena: TButton;
    btnSmazatClena: TButton;
    lblStav: TLabel;
    TimerSync: TTimer;
    Label1: TLabel;
    lblObtiznost: TLabel;
    cbObtiznost: TComboBox;
    procedure FormCreate(Sender: TObject);
    procedure GridDochazkaDrawCell(Sender: TObject; ACol, ARow: Integer;
      Rect: TRect; State: TGridDrawState);
    procedure GridDochazkaMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure btnPridatClenaClick(Sender: TObject);
    procedure btnSmazatClenaClick(Sender: TObject);
    procedure btnNovyTydenClick(Sender: TObject);
    procedure cbTydnyChange(Sender: TObject);
    procedure btnSyncClick(Sender: TObject);
    procedure TimerSyncTimer(Sender: TObject);
    procedure chkAutoSyncClick(Sender: TObject);
    procedure btnOdemknoutClick(Sender: TObject);
    procedure btnDiscordClick(Sender: TObject);
  private
    FUpdating: Boolean;
    FOdemknuto: Boolean;
    procedure AktualizujStavOdemknuti;
    function OverHesloVedeni: Boolean;
    procedure NastavHlavickuGridu(const DatumPondeli: TDate);
    procedure PrepocitatRadek(ARow: Integer);
    procedure PridatRadekDoGridu(const Jmeno: string; const Dny: array of Integer; Zaplaceno: Boolean);
    function AktualniKlicTydne: string;
    procedure NactiSeznamTydnuZCloudu;
    procedure NactiTydenZCloudu(const KlicTydne: string);
    procedure UlozTydenDoCloudu;
  public
  end;

var
  Form1: TForm1;

const
  // SEM VLOŽ SVOU ADRESU Z FIREBASE (bez lomítka na konci)
  FIREBASE_URL = 'https://triton-dungeon-default-rtdb.europe-west1.firebasedatabase.app';
  ZAKLADNI_POPLATEK = 3.00;

  // Hodnoty pro obtížnosti (index 1 = Lehký, 2 = Střední, 3 = Těžký)
  PRISPEVEK_B: array[1..3] of Double = (0.20, 0.40, 0.60);
  PRISPEVEK_KAMENY: array[1..3] of Integer = (75, 100, 125);

  // Sloupce gridu
  COL_JMENO = 0;
  COL_DEN_START = 1;
  COL_DEN_END = 7;
  COL_SLEVA = 8;
  COL_POPLATEK = 9;
  COL_KAMENY = 10;
  COL_ZAPLACENO = 11;

  // SHA-256 otisk hesla vedení (výchozí heslo: TRITON2026)
  HESLO_VEDENI_SHA256 = 'cd44141c6cb89a1af36e937aab5edb97c2386ed4e615af6b12051a44a9248861';

implementation

{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
begin
  GridDochazka.ColCount := 12;
  GridDochazka.ColWidths[COL_JMENO] := 150;
  for var i := COL_DEN_START to COL_DEN_END do
    GridDochazka.ColWidths[i] := 85;
  GridDochazka.ColWidths[COL_SLEVA] := 85;
  GridDochazka.ColWidths[COL_POPLATEK] := 85;
  GridDochazka.ColWidths[COL_KAMENY] := 105;
  GridDochazka.ColWidths[COL_ZAPLACENO] := 80;

  GridDochazka.Cells[COL_JMENO, 0] := 'Člen cechu';
  GridDochazka.Cells[COL_SLEVA, 0] := 'Přispěl (B)';
  GridDochazka.Cells[COL_POPLATEK, 0] := 'Doplatit';
  GridDochazka.Cells[COL_KAMENY, 0] := 'Kámen Atlantidy';
  GridDochazka.Cells[COL_ZAPLACENO, 0] := 'Zaplaceno';

  cbObtiznost.Items.Clear;
  cbObtiznost.Items.Add('Lehký (0,2B + 75)');
  cbObtiznost.Items.Add('Střední (0,4B + 100)');
  cbObtiznost.Items.Add('Těžký (0,6B + 125)');
  cbObtiznost.ItemIndex := 1; // Výchozí: Střední

  FOdemknuto := False;
  AktualizujStavOdemknuti;

  NastavHlavickuGridu(StartOfTheWeek(Date));
  NactiSeznamTydnuZCloudu;
end;

procedure TForm1.AktualizujStavOdemknuti;
begin
  btnNovyTyden.Enabled := FOdemknuto;
  edtNovyClen.Enabled := FOdemknuto;
  btnPridatClena.Enabled := FOdemknuto;
  btnSmazatClena.Enabled := FOdemknuto;
  cbObtiznost.Enabled := FOdemknuto;

  if FOdemknuto then
  begin
    btnOdemknout.Caption := 'Zamknout úpravy';
    lblRezim.Caption := 'Režim: Vedení (úpravy povoleny)';
    lblRezim.Font.Color := clGreen;
  end
  else
  begin
    btnOdemknout.Caption := 'Odemknout úpravy';
    lblRezim.Caption := 'Režim: Jen ke čtení';
    lblRezim.Font.Color := clMaroon;
  end;
end;

function TForm1.OverHesloVedeni: Boolean;
var
  ZadaneHeslo, HashZadane: string;
begin
  Result := False;
  ZadaneHeslo := '';
  if not InputQuery('Přihlášení vedení cechu', 'Zadej heslo pro úpravy a zápis:', ZadaneHeslo) then
    Exit;

  HashZadane := LowerCase(THashSHA2.GetHashString(ZadaneHeslo, SHA256));
  if SameText(HashZadane, HESLO_VEDENI_SHA256) then
    Result := True
  else
    MessageDlg('Nesprávné heslo. Zůstáváš v režimu jen ke čtení.', mtWarning, [mbOK], 0);
end;

procedure TForm1.btnOdemknoutClick(Sender: TObject);
begin
  if FOdemknuto then
  begin
    FOdemknuto := False;
    AktualizujStavOdemknuti;
  end
  else if OverHesloVedeni then
  begin
    FOdemknuto := True;
    AktualizujStavOdemknuti;
  end;
end;

procedure TForm1.NastavHlavickuGridu(const DatumPondeli: TDate);
begin
  for var i := 0 to 6 do
    GridDochazka.Cells[COL_DEN_START + i, 0] := FormatDateTime('d.m.yyyy', DatumPondeli + i);
end;

function TForm1.AktualniKlicTydne: string;
begin
  if cbTydny.ItemIndex >= 0 then
    Result := cbTydny.Items[cbTydny.ItemIndex]
  else
    Result := FormatDateTime('yyyy-mm-dd', StartOfTheWeek(Date));
end;

procedure TForm1.PrepocitatRadek(ARow: Integer);
var
  Col, Obtiznost, CelkemKameny: Integer;
  PrispelB, Doplatit: Double;
begin
  PrispelB := 0.0;
  CelkemKameny := 0;

  for Col := COL_DEN_START to COL_DEN_END do
  begin
    Obtiznost := StrToIntDef(GridDochazka.Cells[Col, ARow], 0);
    if Obtiznost in [1..3] then
    begin
      PrispelB := PrispelB + PRISPEVEK_B[Obtiznost];
      CelkemKameny := CelkemKameny + PRISPEVEK_KAMENY[Obtiznost];
    end;
  end;

  Doplatit := ZAKLADNI_POPLATEK - PrispelB;
  if Doplatit < 0 then
    Doplatit := 0.00;

  GridDochazka.Cells[COL_SLEVA, ARow] := FormatFloat('0.00', PrispelB) + 'B';
  GridDochazka.Cells[COL_POPLATEK, ARow] := FormatFloat('0.00', Doplatit) + 'B';
  GridDochazka.Cells[COL_KAMENY, ARow] := IntToStr(CelkemKameny) + ' ks';
end;

procedure TForm1.PridatRadekDoGridu(const Jmeno: string; const Dny: array of Integer; Zaplaceno: Boolean);
var
  R, Val: Integer;
begin
  if (GridDochazka.RowCount = 2) and (GridDochazka.Cells[COL_JMENO, 1] = '') then
    R := 1
  else
  begin
    R := GridDochazka.RowCount;
    GridDochazka.RowCount := R + 1;
  end;

  GridDochazka.Cells[COL_JMENO, R] := Jmeno;
  for var i := 0 to 6 do
  begin
    if (i <= High(Dny)) and (Dny[i] in [1..3]) then
      Val := Dny[i]
    else
      Val := 0;
    GridDochazka.Cells[COL_DEN_START + i, R] := IntToStr(Val);
  end;

  if Zaplaceno then
    GridDochazka.Cells[COL_ZAPLACENO, R] := '1'
  else
    GridDochazka.Cells[COL_ZAPLACENO, R] := '0';

  PrepocitatRadek(R);
end;

procedure TForm1.GridDochazkaDrawCell(Sender: TObject; ACol, ARow: Integer;
  Rect: TRect; State: TGridDrawState);
var
  CheckRect: TRect;
  CheckState: UINT;
  TextStr, KodObtiznosti: string;
  Obtiznost: Integer;
begin
  if (ARow > 0) and (GridDochazka.Cells[COL_JMENO, ARow] <> '') then
  begin
    // Dny v týdnu (1..7)
    if ACol in [COL_DEN_START..COL_DEN_END] then
    begin
      Obtiznost := StrToIntDef(GridDochazka.Cells[ACol, ARow], 0);
      case Obtiznost of
        1: begin
             GridDochazka.Canvas.Brush.Color := $00FFF2E6; // Světle modrá (Lehký)
             KodObtiznosti := 'L';
           end;
        2: begin
             GridDochazka.Canvas.Brush.Color := $00E6FFE6; // Světle zelená (Střední)
             KodObtiznosti := 'S';
           end;
        3: begin
             GridDochazka.Canvas.Brush.Color := $00E6F0FF; // Světle oranžová (Těžký)
             KodObtiznosti := 'T';
           end;
      else
        GridDochazka.Canvas.Brush.Color := clWindow;
        KodObtiznosti := '';
      end;

      GridDochazka.Canvas.FillRect(Rect);

      CheckRect := Rect;
      InflateRect(CheckRect, -((Rect.Width - 16) div 2), -((Rect.Height - 16) div 2));
      if KodObtiznosti <> '' then
        OffsetRect(CheckRect, -10, 0);

      CheckState := DFCS_BUTTONCHECK;
      if Obtiznost in [1..3] then
        CheckState := CheckState or DFCS_CHECKED;

      DrawFrameControl(GridDochazka.Canvas.Handle, CheckRect, DFC_BUTTON, CheckState);

      if KodObtiznosti <> '' then
      begin
        GridDochazka.Canvas.Font.Style := [fsBold];
        GridDochazka.Canvas.Font.Color := clWindowText;
        GridDochazka.Canvas.TextOut(CheckRect.Right + 5, Rect.Top + 6, KodObtiznosti);
      end;
    end
    // Sloupec Zaplaceno
    else if ACol = COL_ZAPLACENO then
    begin
      if GridDochazka.Cells[COL_ZAPLACENO, ARow] = '1' then
        GridDochazka.Canvas.Brush.Color := $00E6FFE6
      else
        GridDochazka.Canvas.Brush.Color := $00E6E6FF;

      GridDochazka.Canvas.FillRect(Rect);
      CheckRect := Rect;
      InflateRect(CheckRect, -((Rect.Width - 16) div 2), -((Rect.Height - 16) div 2));

      CheckState := DFCS_BUTTONCHECK;
      if GridDochazka.Cells[COL_ZAPLACENO, ARow] = '1' then
        CheckState := CheckState or DFCS_CHECKED;

      DrawFrameControl(GridDochazka.Canvas.Handle, CheckRect, DFC_BUTTON, CheckState);
    end
    // Tučné zvýraznění sloupce Doplatit a Kameny
    else if (ACol = COL_POPLATEK) or (ACol = COL_KAMENY) then
    begin
      GridDochazka.Canvas.Brush.Color := clWindow;
      GridDochazka.Canvas.FillRect(Rect);
      GridDochazka.Canvas.Font.Style := [fsBold];
      TextStr := GridDochazka.Cells[ACol, ARow];
      GridDochazka.Canvas.TextOut(Rect.Left + 8, Rect.Top + 5, TextStr);
    end;
  end;
end;

procedure TForm1.GridDochazkaMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Col, Row, ZvolenaObtiznost: Integer;
begin
  if Button <> mbLeft then Exit;
  if not FOdemknuto then Exit;

  GridDochazka.MouseToCell(X, Y, Col, Row);

  if (Row > 0) and (GridDochazka.Cells[COL_JMENO, Row] <> '') then
  begin
    if Col in [COL_DEN_START..COL_DEN_END] then
    begin
      ZvolenaObtiznost := cbObtiznost.ItemIndex + 1; // 1 = Lehký, 2 = Střední, 3 = Těžký
      if not (ZvolenaObtiznost in [1..3]) then
        ZvolenaObtiznost := 2;

      // Pokud už je buňka zaškrtnutá, kliknutím ji odškrtneme; jinak nastavíme zvolenou obtížnost
      if StrToIntDef(GridDochazka.Cells[Col, Row], 0) > 0 then
        GridDochazka.Cells[Col, Row] := '0'
      else
        GridDochazka.Cells[Col, Row] := IntToStr(ZvolenaObtiznost);

      PrepocitatRadek(Row);
      GridDochazka.Invalidate;
      UlozTydenDoCloudu;
    end
    else if Col = COL_ZAPLACENO then
    begin
      if GridDochazka.Cells[COL_ZAPLACENO, Row] = '1' then
        GridDochazka.Cells[COL_ZAPLACENO, Row] := '0'
      else
        GridDochazka.Cells[COL_ZAPLACENO, Row] := '1';

      GridDochazka.Invalidate;
      UlozTydenDoCloudu;
    end;
  end;
end;

procedure TForm1.btnPridatClenaClick(Sender: TObject);
var
  Jmeno: string;
  PrazdneDny: array[0..6] of Integer;
begin
  if not FOdemknuto then Exit;

  Jmeno := Trim(edtNovyClen.Text);
  if Jmeno = '' then Exit;

  for var i := 0 to 6 do PrazdneDny[i] := 0;
  PridatRadekDoGridu(Jmeno, PrazdneDny, False);
  edtNovyClen.Clear;
  GridDochazka.Invalidate;
  UlozTydenDoCloudu;
end;

procedure TForm1.btnSmazatClenaClick(Sender: TObject);
var
  SelRow: Integer;
begin
  if not FOdemknuto then Exit;

  SelRow := GridDochazka.Row;
  if (SelRow <= 0) or (GridDochazka.Cells[COL_JMENO, SelRow] = '') then Exit;

  if MessageDlg('Opravdu odebrat člena "' + GridDochazka.Cells[COL_JMENO, SelRow] + '" z tohoto týdne?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    if GridDochazka.RowCount = 2 then
    begin
      for var c := 0 to GridDochazka.ColCount - 1 do GridDochazka.Cells[c, 1] := '';
    end
    else
    begin
      for var r := SelRow to GridDochazka.RowCount - 2 do
        for var c := 0 to GridDochazka.ColCount - 1 do
          GridDochazka.Cells[c, r] := GridDochazka.Cells[c, r + 1];
      GridDochazka.RowCount := GridDochazka.RowCount - 1;
    end;
    GridDochazka.Invalidate;
    UlozTydenDoCloudu;
  end;
end;

procedure TForm1.btnNovyTydenClick(Sender: TObject);
var
  NovyKlic: string;
  DatumPondeli: TDate;
begin
  if not FOdemknuto then Exit;

  DatumPondeli := StartOfTheWeek(Date);
  NovyKlic := FormatDateTime('yyyy-mm-dd', DatumPondeli);
  if not InputQuery('Nový týden', 'Zadej datum pondělí (RRRR-MM-DD):', NovyKlic) then Exit;

  if cbTydny.Items.IndexOf(NovyKlic) = -1 then
    cbTydny.Items.Add(NovyKlic);
  cbTydny.ItemIndex := cbTydny.Items.IndexOf(NovyKlic);

  try
    NastavHlavickuGridu(ISO8601ToDate(NovyKlic));
  except
  end;

  for var r := 1 to GridDochazka.RowCount - 1 do
  begin
    if GridDochazka.Cells[COL_JMENO, r] <> '' then
    begin
      for var c := COL_DEN_START to COL_DEN_END do GridDochazka.Cells[c, r] := '0';
      GridDochazka.Cells[COL_ZAPLACENO, r] := '0';
      PrepocitatRadek(r);
    end;
  end;
  GridDochazka.Invalidate;
  UlozTydenDoCloudu;
end;

procedure TForm1.UlozTydenDoCloudu;
var
  Http: THTTPClient;
  JsonRoot, JsonClen: TJSONObject;
  JsonArrDny: TJSONArray;
  Stream: TStringStream;
  Klic: string;
begin
  if FUpdating then Exit;
  if not FOdemknuto then
  begin
    lblStav.Caption := 'Uložení zablokováno (režim jen ke čtení)';
    Exit;
  end;

  Klic := AktualniKlicTydne;

  JsonRoot := TJSONObject.Create;
  Http := THTTPClient.Create;
  try
    for var r := 1 to GridDochazka.RowCount - 1 do
    begin
      if GridDochazka.Cells[COL_JMENO, r] <> '' then
      begin
        JsonClen := TJSONObject.Create;
        JsonArrDny := TJSONArray.Create;
        for var c := COL_DEN_START to COL_DEN_END do
          JsonArrDny.Add(StrToIntDef(GridDochazka.Cells[c, r], 0));

        JsonClen.AddPair('dny', JsonArrDny);
        JsonClen.AddPair('zaplaceno', TJSONBool.Create(GridDochazka.Cells[COL_ZAPLACENO, r] = '1'));
        JsonRoot.AddPair(GridDochazka.Cells[COL_JMENO, r], JsonClen);
      end;
    end;

    Stream := TStringStream.Create(JsonRoot.ToJSON, TEncoding.UTF8);
    try
      Http.Put(FIREBASE_URL + '/tydny/' + Klic + '.json', Stream);
      lblStav.Caption := 'Uloženo v cloudu (' + FormatDateTime('hh:nn:ss', Now) + ')';
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
      lblStav.Caption := 'Chyba odesílání: ' + E.Message;
  end;
  Http.Free;
  JsonRoot.Free;
end;

procedure TForm1.NactiSeznamTydnuZCloudu;
var
  Http: THTTPClient;
  JsonVal: TJSONValue;
  JsonObj: TJSONObject;
  Vybrany, JsonText: string;
  StreamResp: TStringStream;
begin
  Vybrany := AktualniKlicTydne;
  Http := THTTPClient.Create;
  try
    StreamResp := TStringStream.Create('', TEncoding.UTF8);
    try
      Http.Get(FIREBASE_URL + '/tydny.json?shallow=true', StreamResp);
      JsonText := StreamResp.DataString;
    finally
      StreamResp.Free;
    end;

    if (JsonText <> '') and (JsonText <> 'null') then
    begin
      JsonVal := TJSONObject.ParseJSONValue(JsonText);
      if JsonVal is TJSONObject then
      begin
        JsonObj := TJSONObject(JsonVal);
        cbTydny.Items.BeginUpdate;
        try
          cbTydny.Items.Clear;
          for var Pair in JsonObj do
            cbTydny.Items.Add(Pair.JsonString.Value);
        finally
          cbTydny.Items.EndUpdate;
        end;
        JsonVal.Free;
      end;
    end;

    if cbTydny.Items.Count = 0 then
      cbTydny.Items.Add(FormatDateTime('yyyy-mm-dd', StartOfTheWeek(Date)));

    if cbTydny.Items.IndexOf(Vybrany) >= 0 then
      cbTydny.ItemIndex := cbTydny.Items.IndexOf(Vybrany)
    else
      cbTydny.ItemIndex := cbTydny.Items.Count - 1;

    NactiTydenZCloudu(AktualniKlicTydne);
  except
    lblStav.Caption := 'Offline režim (nelze se připojit k databázi)';
  end;
  Http.Free;
end;

procedure TForm1.NactiTydenZCloudu(const KlicTydne: string);
var
  Http: THTTPClient;
  JsonVal, ItemVal: TJSONValue;
  JsonObj, JsonClen: TJSONObject;
  JsonDny: TJSONArray;
  Dny: array[0..6] of Integer;
  Zaplaceno: Boolean;
  JsonText: string;
  StreamResp: TStringStream;
begin
  FUpdating := True;
  Http := THTTPClient.Create;
  try
    try
      NastavHlavickuGridu(ISO8601ToDate(KlicTydne));
    except
    end;

    StreamResp := TStringStream.Create('', TEncoding.UTF8);
    try
      Http.Get(FIREBASE_URL + '/tydny/' + KlicTydne + '.json', StreamResp);
      JsonText := StreamResp.DataString;
    finally
      StreamResp.Free;
    end;

    GridDochazka.RowCount := 2;
    for var c := 0 to GridDochazka.ColCount - 1 do GridDochazka.Cells[c, 1] := '';

    if (JsonText <> '') and (JsonText <> 'null') then
    begin
      JsonVal := TJSONObject.ParseJSONValue(JsonText);
      if JsonVal is TJSONObject then
      begin
        JsonObj := TJSONObject(JsonVal);
        for var Pair in JsonObj do
        begin
          JsonClen := Pair.JsonValue as TJSONObject;
          JsonDny := JsonClen.GetValue('dny') as TJSONArray;
          for var i := 0 to 6 do
          begin
            Dny[i] := 0;
            if (JsonDny <> nil) and (i < JsonDny.Count) then
            begin
              ItemVal := JsonDny.Items[i];
              // Zpětná kompatibilita se starým formátem (true = výchozí střední 2)
              if ItemVal is TJSONTrue then
                Dny[i] := 2
              else if ItemVal is TJSONNumber then
                Dny[i] := TJSONNumber(ItemVal).AsInt;
            end;
          end;

          Zaplaceno := JsonClen.GetValue('zaplaceno') is TJSONTrue;
          PridatRadekDoGridu(Pair.JsonString.Value, Dny, Zaplaceno);
        end;
        JsonVal.Free;
      end;
    end;
    GridDochazka.Invalidate;
    lblStav.Caption := 'Synchronizováno (' + FormatDateTime('hh:nn:ss', Now) + ')';
  except
    on E: Exception do
      lblStav.Caption := 'Chyba stahování: ' + E.Message;
  end;
  Http.Free;
  FUpdating := False;
end;

procedure TForm1.cbTydnyChange(Sender: TObject);
begin
  NactiTydenZCloudu(AktualniKlicTydne);
end;

procedure TForm1.btnSyncClick(Sender: TObject);
begin
  NactiSeznamTydnuZCloudu;
end;

procedure TForm1.TimerSyncTimer(Sender: TObject);
begin
  if chkAutoSync.Checked then
    NactiTydenZCloudu(AktualniKlicTydne);
end;

procedure TForm1.chkAutoSyncClick(Sender: TObject);
begin
  TimerSync.Enabled := chkAutoSync.Checked;
end;

procedure TForm1.btnDiscordClick(Sender: TObject);
var
  SL: TStringList;
  StavPlatby: string;
begin
  SL := TStringList.Create;
  try
    SL.Add('**TRITON – Přehled příspěvků a poplatků (' + AktualniKlicTydne + ')**');
    SL.Add('```');
    for var r := 1 to GridDochazka.RowCount - 1 do
    begin
      if GridDochazka.Cells[COL_JMENO, r] <> '' then
      begin
        if GridDochazka.Cells[COL_ZAPLACENO, r] = '1' then
          StavPlatby := '[ZAPLACENO]'
        else
          StavPlatby := '[DLUŽÍ]    ';

        SL.Add(Format('%-16s | Přispěl: %-6s | Kameny: %-7s | Doplatit: %-6s | %s',
          [GridDochazka.Cells[COL_JMENO, r],
           GridDochazka.Cells[COL_SLEVA, r],
           GridDochazka.Cells[COL_KAMENY, r],
           GridDochazka.Cells[COL_POPLATEK, r],
           StavPlatby]));
      end;
    end;
    SL.Add('```');
    Clipboard.AsText := SL.Text;
    ShowMessage('Přehled byl zkopírován do schránky. Stačí vložit na Discord (Ctrl+V).');
  finally
    SL.Free;
  end;
end;

end.

