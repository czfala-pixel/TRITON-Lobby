unit tElementy;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Grids, Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TElementyForm = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FScrollBox: TScrollBox;
    procedure GridDrawCell(Sender: TObject; ACol, ARow: Integer; Rect: TRect; State: TGridDrawState);
    procedure VykresliBarevnyRozpis(ACanvas: TCanvas; ARect: TRect; const AText: string);
    procedure VykresliTextSTucnymElementem(ACanvas: TCanvas; ARect: TRect; const AText: string);
    procedure VykresliBunku(ACanvas: TCanvas; ARect: TRect; BgColor, TextColor: TColor;
      FontStyle: TFontStyles; const AText: string; Align: TAlignment = taCenter;
      ZvyraznitElement: Boolean = False; DrawBorder: Boolean = True);
    function BarvaElementu(const AText: string; DefaultColor: TColor = clWhite): TColor;
    function VytvorGrid(AParent: TWinControl; ALeft, ATop, ACols, ARows, ATag: Integer): TStringGrid;
    function VytvorBanner(AParent: TWinControl; ALeft, ATop, AWidth, AHeight: Integer;
      BgColor, TextColor: TColor; const AText: string; FontSize: Integer = 11;
      Align: TAlignment = taCenter): TPanel;
    function VytvorPoznamku(AParent: TWinControl; ALeft, ATop, AWidth: Integer;
      const ANadpis, ARadek1, ARadek2: string; Radek2Bold: Boolean = False): Integer;
    procedure SestavCelyPrehled;
  public
  end;

var
  ElementyForm: TElementyForm;

implementation

{$R *.dfm}

const
  // Tag identifikátory jednotlivých tabulek
  TAG_PREHLED   = 1;
  TAG_ZDROJE    = 2;
  TAG_RUNY      = 4;
  TAG_PRUMKA    = 5;
  TAG_SCHOPKA   = 6;

  // Barvy hlavièek a neutrálních prvkù
  CLR_TMAVE_SEDA        = $00514137; // Antracitová tmavì šedá (hlavní nadpisy) - RGB(55, 65, 81)
  CLR_PODHLAVICKA_SEDA  = $0068635F; // Neutrální bøidlicovì šedá (èásti výbavy) - RGB(95, 99, 104)
  CLR_ZLUTA_SVETLA      = $00CCF2FF; // RGB(255, 242, 204)
  CLR_MODRA_ROZDIL      = $00E89E6D; // RGB(109, 158, 232)

  // Barvy jednotlivých elementù (formát $00BBGGRR)
  CLR_EL_VITR           = $00D7F0CD; // Jemná mátovì zelená - RGB(205, 240, 215)
  CLR_EL_BLESK          = $00B2F2FF; // Teplá žlutá - RGB(255, 242, 178)
  CLR_EL_OHEN           = $00BCCCFF; // Korálovì oranžovo-èervená - RGB(255, 204, 188)
  CLR_EL_TEMNOTA        = $00E9D2D9; // Levandulovì fialová - RGB(217, 210, 233)
  CLR_EL_ZEME           = $00CDDEEB; // Pískovì hnìdá - RGB(235, 222, 205)
  CLR_EL_LED            = $00FCEAD2; // Ledovì modrá - RGB(210, 238, 252)

function TElementyForm.BarvaElementu(const AText: string; DefaultColor: TColor): TColor;
begin
  if Pos('vìtru', AText) > 0 then
    Result := CLR_EL_VITR
  else if Pos('blesku', AText) > 0 then
    Result := CLR_EL_BLESK
  else if Pos('ohni', AText) > 0 then
    Result := CLR_EL_OHEN
  else if Pos('temnotì', AText) > 0 then
    Result := CLR_EL_TEMNOTA
  else if Pos('zemi', AText) > 0 then
    Result := CLR_EL_ZEME
  else if Pos('ledu', AText) > 0 then
    Result := CLR_EL_LED
  else
    Result := DefaultColor;
end;

procedure TElementyForm.FormCreate(Sender: TObject);
begin
  Caption := 'Elementy & Výbava (90+)';
  Width := 1360;
  Height := 820;
  Position := poScreenCenter;

  FScrollBox := TScrollBox.Create(Self);
  FScrollBox.Parent := Self;
  FScrollBox.Align := alClient;
  FScrollBox.BorderStyle := bsNone;
  FScrollBox.ParentColor := True;
  FScrollBox.VertScrollBar.Tracking := True;

  SestavCelyPrehled;
end;

function TElementyForm.VytvorGrid(AParent: TWinControl; ALeft, ATop, ACols, ARows, ATag: Integer): TStringGrid;
begin
  Result := TStringGrid.Create(Self);
  Result.Parent := AParent;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.ColCount := ACols;
  Result.RowCount := ARows;
  Result.FixedCols := 0;
  Result.FixedRows := 0;
  Result.DefaultDrawing := False;
  Result.GridLineWidth := 0;
  Result.BorderStyle := bsNone;
  Result.ScrollBars := ssNone;
  Result.ParentColor := True;
  Result.Tag := ATag;
  Result.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine];
  Result.OnDrawCell := GridDrawCell;
end;

function TElementyForm.VytvorBanner(AParent: TWinControl; ALeft, ATop, AWidth, AHeight: Integer;
  BgColor, TextColor: TColor; const AText: string; FontSize: Integer; Align: TAlignment): TPanel;
begin
  Result := TPanel.Create(Self);
  Result.Parent := AParent;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.Width := AWidth;
  Result.Height := AHeight;
  Result.BevelOuter := bvNone;
  Result.ParentBackground := False;
  Result.StyleElements := [];
  Result.Color := BgColor;
  Result.Font.Name := 'Segoe UI';
  Result.Font.Size := FontSize;
  Result.Font.Style := [fsBold];
  Result.Font.Color := TextColor;
  Result.Alignment := Align;
  Result.Caption := AText;
end;

function TElementyForm.VytvorPoznamku(AParent: TWinControl; ALeft, ATop, AWidth: Integer;
  const ANadpis, ARadek1, ARadek2: string; Radek2Bold: Boolean): Integer;
var
  lblNadpis, lbl1, lbl2: TLabel;
begin
  lblNadpis := TLabel.Create(Self);
  lblNadpis.Parent := AParent;
  lblNadpis.Left := ALeft;
  lblNadpis.Top := ATop;
  lblNadpis.Font.Name := 'Segoe UI';
  lblNadpis.Font.Size := 10;
  lblNadpis.Font.Style := [fsBold];
  lblNadpis.Font.Color := clBlack;
  lblNadpis.Caption := ANadpis;

  lbl1 := TLabel.Create(Self);
  lbl1.Parent := AParent;
  lbl1.Left := ALeft;
  lbl1.Top := ATop + 22;
  lbl1.Font.Name := 'Segoe UI';
  lbl1.Font.Size := 10;
  lbl1.Font.Color := clBlack;
  lbl1.Caption := ARadek1;

  lbl2 := TLabel.Create(Self);
  lbl2.Parent := AParent;
  lbl2.Left := ALeft;
  lbl2.Top := ATop + 44;
  lbl2.Font.Name := 'Segoe UI';
  lbl2.Font.Size := 10;
  lbl2.Font.Color := clBlack;
  if Radek2Bold then
    lbl2.Font.Style := [fsBold];
  lbl2.Caption := ARadek2;

  Result := ATop + 72;
end;

procedure TElementyForm.SestavCelyPrehled;
var
  gPrehled, gZdroje, gRuny, gPrumka, gSchopka: TStringGrid;
  i, LeftColX, RightColX, YLeft, YRight, SetWidth, RightWidth: Integer;
begin
  // =========================================================================
  // LEVÝ SLOUPEC: UPOZORNÌNÍ + PRÙMKA SET + SCHOPKA SET
  // =========================================================================
  LeftColX := 16;
  YLeft := 16;
  SetWidth := 632;

  // Èervený banner nahoøe
  VytvorBanner(FScrollBox, LeftColX, YLeft, SetWidth, 32,
    RGB(210, 35, 35), clWhite, 'VE VÝBAVÌ SE LIŠÍ JENOM TOÈKA NA HELMU!!', 11);
  Inc(YLeft, 42);

  // --- PRÙMKA SET (12 øádkù: 0..11) ---
  VytvorBanner(FScrollBox, LeftColX, YLeft, SetWidth, 34, CLR_TMAVE_SEDA, clWhite, 'PRÙMKA SET', 14);
  Inc(YLeft, 34);

  gPrumka := VytvorGrid(FScrollBox, LeftColX, YLeft, 3, 12, TAG_PRUMKA);
  for i := 0 to 2 do gPrumka.ColWidths[i] := 210;
  gPrumka.DefaultRowHeight := 24;
  gPrumka.Width := SetWidth;
  gPrumka.Height := (12 * 24) + 2;

  gPrumka.Cells[0, 0] := 'BRNKO';                       gPrumka.Cells[1, 0] := 'HELMA';                       gPrumka.Cells[2, 0] := 'NÁRAMEK';
  gPrumka.Cells[0, 1] := 'Odolnost proti vìtru 15%';    gPrumka.Cells[1, 1] := 'Odolnost proti vìtru 15%';    gPrumka.Cells[2, 1] := 'Odolnost proti ohni 15%';
  gPrumka.Cells[0, 2] := 'Odolnost proti blesku 15%';   gPrumka.Cells[1, 2] := 'Odolnost proti blesku 15%';   gPrumka.Cells[2, 2] := 'Silný proti zvíøatùm 20%';
  gPrumka.Cells[0, 3] := 'Odolnost proti ohni 15%';     gPrumka.Cells[1, 3] := 'Silný proti zvíøatùm 20%';    gPrumka.Cells[2, 3] := 'Silný proti ïáblu 20%';
  gPrumka.Cells[0, 4] := 'Silný proti meteorùm 7%';     gPrumka.Cells[1, 4] := 'Silný proti ïáblu 20%';       gPrumka.Cells[2, 4] := 'Silný proti bossùm 7%';
  gPrumka.Cells[0, 5] := '';                            gPrumka.Cells[1, 5] := 'Kritický útok 5%';            gPrumka.Cells[2, 5] := '20% drop bonus';

  gPrumka.Cells[0, 6]  := 'NÁUŠNICE';                    gPrumka.Cells[1, 6]  := 'BOTY';                        gPrumka.Cells[2, 6]  := 'ŠTÍT';
  gPrumka.Cells[0, 7]  := 'Silný proti zvíøatùm 20%';    gPrumka.Cells[1, 7]  := 'Silný proti meteorùm 7%';     gPrumka.Cells[2, 7]  := 'Silný proti zvíøatùm 20%';
  gPrumka.Cells[0, 8]  := 'Silný proti ïáblu 20%';       gPrumka.Cells[1, 8]  := '12% na kritický zásah';       gPrumka.Cells[2, 8]  := 'Silný proti ïáblu 20%';
  gPrumka.Cells[0, 9]  := 'Silný proti meteorùm 7%';     gPrumka.Cells[1, 9]  := 'NÁHRDELNÍK';                  gPrumka.Cells[2, 9]  := 'Silný proti bossùm 7%';
  gPrumka.Cells[0, 10] := 'Silný proti bossùm 7%';       gPrumka.Cells[1, 10] := 'Silný proti meteorùm 7%';     gPrumka.Cells[2, 10] := 'Kritický útok 5%';
  gPrumka.Cells[0, 11] := '20% drop bonus';              gPrumka.Cells[1, 11] := '12% na kritický zásah';       gPrumka.Cells[2, 11] := '';

  Inc(YLeft, gPrumka.Height + 20);

  // --- SCHOPKA SET (12 øádkù: 0..11) ---
  VytvorBanner(FScrollBox, LeftColX, YLeft, SetWidth, 34, CLR_TMAVE_SEDA, clWhite, 'SCHOPKA SET', 14);
  Inc(YLeft, 34);

  gSchopka := VytvorGrid(FScrollBox, LeftColX, YLeft, 3, 12, TAG_SCHOPKA);
  for i := 0 to 2 do gSchopka.ColWidths[i] := 210;
  gSchopka.DefaultRowHeight := 24;
  gSchopka.Width := SetWidth;
  gSchopka.Height := (12 * 24) + 2;

  gSchopka.Cells[0, 0] := 'BRNKO';                       gSchopka.Cells[1, 0] := 'HELMA';                       gSchopka.Cells[2, 0] := 'NÁRAMEK';
  gSchopka.Cells[0, 1] := 'Odolnost proti vìtru 15%';    gSchopka.Cells[1, 1] := 'Odolnost proti vìtru 15%';    gSchopka.Cells[2, 1] := 'Odolnost proti ohni 15%';
  gSchopka.Cells[0, 2] := 'Odolnost proti blesku 15%';   gSchopka.Cells[1, 2] := 'Odolnost proti blesku 15%';   gSchopka.Cells[2, 2] := 'Silný proti zvíøatùm 20%';
  gSchopka.Cells[0, 3] := 'Odolnost proti ohni 15%';     gSchopka.Cells[1, 3] := 'Silný proti zvíøatùm 20%';    gSchopka.Cells[2, 3] := 'Silný proti ïáblu 20%';
  gSchopka.Cells[0, 4] := 'Silný proti meteorùm 7%';     gSchopka.Cells[1, 4] := 'Silný proti ïáblu 20%';       gSchopka.Cells[2, 4] := 'Silný proti bossùm 7%';
  gSchopka.Cells[0, 5] := 'Rychlost kouzla 20%';         gSchopka.Cells[1, 5] := 'Silný proti bossùm 7%';       gSchopka.Cells[2, 5] := '20% drop bonus';

  gSchopka.Cells[0, 6]  := 'NÁUŠNICE';                    gSchopka.Cells[1, 6]  := 'BOTY';                        gSchopka.Cells[2, 6]  := 'ŠTÍT';
  gSchopka.Cells[0, 7]  := 'Silný proti zvíøatùm 20%';    gSchopka.Cells[1, 7]  := '12% na kritický zásah';       gSchopka.Cells[2, 7]  := 'Silný proti zvíøatùm 20%';
  gSchopka.Cells[0, 8]  := 'Silný proti ïáblu 20%';       gSchopka.Cells[1, 8]  := 'NÁHRDELNÍK';                  gSchopka.Cells[2, 8]  := 'Silný proti ïáblu 20%';
  gSchopka.Cells[0, 9]  := 'Silný proti meteorùm 7%';     gSchopka.Cells[1, 9]  := '12% na kritický zásah';       gSchopka.Cells[2, 9]  := 'Silný proti bossùm 7%';
  gSchopka.Cells[0, 10] := 'Silný proti bossùm 7%';       gSchopka.Cells[1, 10] := '';                            gSchopka.Cells[2, 10] := 'Kritický útok 5%';
  gSchopka.Cells[0, 11] := '20% drop bonus';              gSchopka.Cells[1, 11] := '';                            gSchopka.Cells[2, 11] := '';

  // =========================================================================
  // PRAVÝ SLOUPEC: RUNY -> PØEHLED -> ZDROJE -> POZNÁMKY
  // =========================================================================
  RightColX := LeftColX + SetWidth + 24;
  YRight := 16;
  RightWidth := 642;

  // --- 1. RUNY ---
  VytvorBanner(FScrollBox, RightColX, YRight, RightWidth, 34, CLR_TMAVE_SEDA, clWhite, 'RUNY', 14);
  Inc(YRight, 34);
  VytvorBanner(FScrollBox, RightColX, YRight, RightWidth, 26, clWhite, clBlack, 'Staèí mít 28+ (2x III + 1x II)', 10);
  Inc(YRight, 26);
  VytvorBanner(FScrollBox, RightColX, YRight, RightWidth, 26, CLR_PODHLAVICKA_SEDA, clWhite, 'HELMA, ŠTÍT A BOTY', 10);
  Inc(YRight, 26);

  gRuny := VytvorGrid(FScrollBox, RightColX, YRight, 3, 1, TAG_RUNY);
  gRuny.ColWidths[0] := 214;
  gRuny.ColWidths[1] := 214;
  gRuny.ColWidths[2] := 214;
  gRuny.DefaultRowHeight := 28;
  gRuny.Width := RightWidth;
  gRuny.Height := 30;

  gRuny.Cells[0, 0] := 'Odolnost proti temnotì';
  gRuny.Cells[1, 0] := 'Odolnost proti zemi';
  gRuny.Cells[2, 0] := 'Odolnost proti ledu';

  Inc(YRight, gRuny.Height + 16);

  // --- 2. HLAVNÍ PØEHLED ELEMENTÙ (90+ NENÍ CAP!) ---
  gPrehled := VytvorGrid(FScrollBox, RightColX, YRight, 3, 7, TAG_PREHLED);
  gPrehled.ColWidths[0] := 310;
  gPrehled.ColWidths[1] := 140;
  gPrehled.ColWidths[2] := 190;
  gPrehled.DefaultRowHeight := 26;
  gPrehled.RowHeights[0] := 30;
  gPrehled.Width := RightWidth;
  gPrehled.Height := 30 + (6 * 26) + 2;

  gPrehled.Cells[0, 0] := 'VÝBAVA + RUNY + ROZVOJ + BIOLOG + ALCHA';
  gPrehled.Cells[1, 0] := '90+ (NENÍ CAP!)';
  gPrehled.Cells[2, 0] := 'ELEMENT';

  gPrehled.Cells[0, 1] := '30% + 0% + 20% + 15% + 27%'; gPrehled.Cells[1, 1] := '92%'; gPrehled.Cells[2, 1] := 'Odolnost proti vìtru';
  gPrehled.Cells[0, 2] := '30% + 0% + 20% + 15% + 27%'; gPrehled.Cells[1, 2] := '92%'; gPrehled.Cells[2, 2] := 'Odolnost proti blesku';
  gPrehled.Cells[0, 3] := '30% + 0% + 20% + 15% + 27%'; gPrehled.Cells[1, 3] := '92%'; gPrehled.Cells[2, 3] := 'Odolnost proti ohni';
  gPrehled.Cells[0, 4] := '0% + 28% + 20% + 15% + 27%'; gPrehled.Cells[1, 4] := '90%'; gPrehled.Cells[2, 4] := 'Odolnost proti temnotì';
  gPrehled.Cells[0, 5] := '0% + 28% + 20% + 15% + 27%'; gPrehled.Cells[1, 5] := '90%'; gPrehled.Cells[2, 5] := 'Odolnost proti zemi';
  gPrehled.Cells[0, 6] := '0% + 28% + 20% + 15% + 27%'; gPrehled.Cells[1, 6] := '90%'; gPrehled.Cells[2, 6] := 'Odolnost proti ledu';

  Inc(YRight, gPrehled.Height + 16);

  // --- 3. ROZVOJ / BIOLOG / MYTHIC ALCHA ---
  gZdroje := VytvorGrid(FScrollBox, RightColX, YRight, 2, 3, TAG_ZDROJE);
  gZdroje.ColWidths[0] := 160;
  gZdroje.ColWidths[1] := 110;
  gZdroje.DefaultRowHeight := 26;
  gZdroje.Width := 272;
  gZdroje.Height := (3 * 26) + 2;

  gZdroje.Cells[0, 0] := 'ROZVOJ';       gZdroje.Cells[1, 0] := '20%';
  gZdroje.Cells[0, 1] := 'BIOLOG';       gZdroje.Cells[1, 1] := '15%';
  gZdroje.Cells[0, 2] := 'MYTHIC ALCHA'; gZdroje.Cells[1, 2] := '27%';

  Inc(YRight, gZdroje.Height + 16);

  // --- 4. POZNÁMKY ---
  YRight := VytvorPoznamku(FScrollBox, RightColX, YRight, 640,
    'RUNY',
    'Vždycky mìnit equip podle bosse',
    'Toèí se elementy který nejdou natoèit do vìcí (temnota, zem a led)', False);

  VytvorPoznamku(FScrollBox, RightColX, YRight + 6, 640,
    'VÝBAVA',
    'Možnost alternativy, natoèit 2 elementy do náramku a do Helmy jenom jeden',
    'Nutnost natoèit elementy i do schopkového setu!!!', True);
end;

procedure TElementyForm.VykresliBarevnyRozpis(ACanvas: TCanvas; ARect: TRect; const AText: string);
const
  BarvyCasti: array[0..4] of TColor = (clBlack, $000000FF, $00FF0000, $00008000, $000066FF);
var
  Casti: TArray<string>;
  i, CelkovaSirka, X, Y, PlusSirka: Integer;
begin
  Casti := AText.Split([' + ']);
  ACanvas.Font.Style := [fsBold];
  PlusSirka := ACanvas.TextWidth(' + ');

  CelkovaSirka := 0;
  for i := 0 to High(Casti) do
  begin
    Inc(CelkovaSirka, ACanvas.TextWidth(Casti[i]));
    if i < High(Casti) then Inc(CelkovaSirka, PlusSirka);
  end;

  X := ARect.Left + (ARect.Width - CelkovaSirka) div 2;
  Y := ARect.Top + (ARect.Height - ACanvas.TextHeight('Ag')) div 2;

  for i := 0 to High(Casti) do
  begin
    if i <= High(BarvyCasti) then ACanvas.Font.Color := BarvyCasti[i]
    else ACanvas.Font.Color := clBlack;
    ACanvas.TextOut(X, Y, Casti[i]);
    Inc(X, ACanvas.TextWidth(Casti[i]));

    if i < High(Casti) then
    begin
      ACanvas.Font.Color := clBlack;
      ACanvas.TextOut(X, Y, ' + ');
      Inc(X, PlusSirka);
    end;
  end;
end;

procedure TElementyForm.VykresliTextSTucnymElementem(ACanvas: TCanvas; ARect: TRect; const AText: string);
const
  KlicovaSlova: array[0..5] of string = ('vìtru', 'blesku', 'ohni', 'temnotì', 'zemi', 'ledu');
var
  Slovo, Pred, Po: string;
  Poz, SirkaCelkem, X, Y: Integer;
  Nalezeno: Boolean;
begin
  ACanvas.Font.Color := clBlack;
  Y := ARect.Top + (ARect.Height - ACanvas.TextHeight('Ag')) div 2;
  Nalezeno := False;

  for Slovo in KlicovaSlova do
  begin
    Poz := Pos(Slovo, AText);
    if Poz > 0 then
    begin
      Pred := Copy(AText, 1, Poz - 1);
      Po := Copy(AText, Poz + Length(Slovo), MaxInt);

      ACanvas.Font.Style := [];
      SirkaCelkem := ACanvas.TextWidth(Pred) + ACanvas.TextWidth(Po);
      ACanvas.Font.Style := [fsBold];
      Inc(SirkaCelkem, ACanvas.TextWidth(Slovo));

      X := ARect.Left + (ARect.Width - SirkaCelkem) div 2;

      ACanvas.Font.Style := [];
      ACanvas.TextOut(X, Y, Pred);
      Inc(X, ACanvas.TextWidth(Pred));

      ACanvas.Font.Style := [fsBold];
      ACanvas.TextOut(X, Y, Slovo);
      Inc(X, ACanvas.TextWidth(Slovo));

      ACanvas.Font.Style := [];
      ACanvas.TextOut(X, Y, Po);
      Nalezeno := True;
      Break;
    end;
  end;

  if not Nalezeno then
  begin
    ACanvas.Font.Style := [];
    DrawText(ACanvas.Handle, PChar(AText), -1, ARect, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end;
end;

procedure TElementyForm.VykresliBunku(ACanvas: TCanvas; ARect: TRect; BgColor, TextColor: TColor;
  FontStyle: TFontStyles; const AText: string; Align: TAlignment; ZvyraznitElement, DrawBorder: Boolean);
var
  R: TRect;
  Flags: UINT;
begin
  ACanvas.Brush.Color := BgColor;
  ACanvas.FillRect(ARect);

  if DrawBorder then
  begin
    ACanvas.Pen.Color := clBlack;
    ACanvas.Pen.Width := 1;
    if ARect.Left = 0 then
    begin
      ACanvas.MoveTo(ARect.Left, ARect.Bottom - 1);
      ACanvas.LineTo(ARect.Left, ARect.Top);
    end;
    if ARect.Top = 0 then
    begin
      ACanvas.MoveTo(ARect.Left, ARect.Top);
      ACanvas.LineTo(ARect.Right - 1, ARect.Top);
    end;
    ACanvas.MoveTo(ARect.Left, ARect.Bottom - 1);
    ACanvas.LineTo(ARect.Right - 1, ARect.Bottom - 1);
    ACanvas.LineTo(ARect.Right - 1, ARect.Top);
  end;

  if AText = '' then Exit;

  ACanvas.Font.Name := 'Segoe UI';
  ACanvas.Font.Size := 10;
  ACanvas.Font.Color := TextColor;
  ACanvas.Font.Style := FontStyle;

  if ZvyraznitElement then
    VykresliTextSTucnymElementem(ACanvas, ARect, AText)
  else
  begin
    R := ARect;
    InflateRect(R, -6, 0);
    case Align of
      taLeftJustify:  Flags := DT_LEFT or DT_VCENTER or DT_SINGLELINE;
      taRightJustify: Flags := DT_RIGHT or DT_VCENTER or DT_SINGLELINE;
    else
      Flags := DT_CENTER or DT_VCENTER or DT_SINGLELINE;
    end;
    DrawText(ACanvas.Handle, PChar(AText), -1, R, Flags);
  end;
end;

procedure TElementyForm.GridDrawCell(Sender: TObject; ACol, ARow: Integer; Rect: TRect; State: TGridDrawState);
var
  Grid: TStringGrid;
  Txt: string;
  Bg, Fg: TColor;
begin
  Grid := Sender as TStringGrid;
  Txt := Grid.Cells[ACol, ARow];

  case Grid.Tag of
    TAG_PREHLED:
      begin
        if ARow = 0 then
        begin
          VykresliBunku(Grid.Canvas, Rect, CLR_TMAVE_SEDA, clWhite, [fsBold], Txt, taCenter);
          Exit;
        end;

        if ACol = 2 then Bg := BarvaElementu(Txt, clWhite)
        else Bg := clWhite;

        if ACol = 0 then
        begin
          VykresliBunku(Grid.Canvas, Rect, Bg, clBlack, [fsBold], '', taCenter);
          VykresliBarevnyRozpis(Grid.Canvas, Rect, Txt);
        end
        else if ACol = 2 then
          VykresliBunku(Grid.Canvas, Rect, Bg, clBlack, [], Txt, taCenter, True)
        else
          VykresliBunku(Grid.Canvas, Rect, Bg, clBlack, [fsBold], Txt, taCenter);
      end;

    TAG_ZDROJE:
      begin
        if ACol = 0 then
        begin
          case ARow of
            0: Fg := $00FF0000;
            1: Fg := $00008000;
            2: Fg := $000066FF;
          else
            Fg := clBlack;
          end;
          VykresliBunku(Grid.Canvas, Rect, CLR_ZLUTA_SVETLA, Fg, [fsBold], Txt, taLeftJustify);
        end
        else
          VykresliBunku(Grid.Canvas, Rect, clWhite, clBlack, [fsBold], Txt, taRightJustify);
      end;

    TAG_RUNY:
      VykresliBunku(Grid.Canvas, Rect, BarvaElementu(Txt, clWhite), clBlack, [], Txt, taCenter, True);

    TAG_PRUMKA, TAG_SCHOPKA:
      begin
        if Txt = '' then
        begin
          VykresliBunku(Grid.Canvas, Rect, Self.Color, clBlack, [], '', taCenter, False, False);
          Exit;
        end;

        if (ARow = 0) or (ARow = 6) or (Txt = 'NÁHRDELNÍK') then
          VykresliBunku(Grid.Canvas, Rect, CLR_PODHLAVICKA_SEDA, clWhite, [fsBold], Txt)
        else if (ARow = 5) and (ACol = 1) then
          VykresliBunku(Grid.Canvas, Rect, CLR_MODRA_ROZDIL, clBlack, [], Txt)
        else
          VykresliBunku(Grid.Canvas, Rect, BarvaElementu(Txt, clWhite), clBlack, [], Txt, taCenter, True);
      end;
  end;
end;

end.
(************* Copied from AI Chat Window ***************
procedure TElementyForm.SestavCelyPrehled;
var
  gPrehled, gZdroje, gRuny, gPrumka, gSchopka: TStringGrid;
    i, LeftColX, RightColX, YLeft, YRight, SetWidth, RightWidth: Integer;
    begin
      // =========================================================================
        // LEVÝ SLOUPEC: UPOZORNÌNÍ + PRÙMKA SET + SCHOPKA SET
          // =========================================================================
            LeftColX := 16;
              YLeft := 16;
                SetWidth := 632;

                  // Èervený banner nahoøe
                    VytvorBanner(FScrollBox, LeftColX,
                    YLeft, SetWidth, 32,
                        RGB(210, 35, 35), clWhite, 'VE VÝBAVÌ SE LIŠÍ JENOM TOÈKA NA HELMU!!', 11);
                          Inc(YLeft, 42);

                            // --- PRÙMKA SET (12 øádkù: 0..11) ---
                              VytvorBanner(FScrollBox, LeftColX, YLeft, SetWidth, 34, CLR_TMAVE_SEDA, clWhite, 'PRÙMKA SET', 14);
                                Inc(YLeft, 34);

                                  gPrumka := VytvorGrid(FScrollBox, LeftColX, YLeft, 3, 12, TAG_PRUMKA);
                                    for i := 0 to 2 do gPrumka.ColWidths[i] := 210;
                                      gPrumka.DefaultRowHeight := 24;
                                        gPrumka.Width := SetWidth;
                                          gPrumka.Height := (12 * 24) + 2;

                                            gPrumka.Cells[0, 0] := 'BRNKO';                       gPrumka.Cells[1, 0] := 'HELMA';                       gPrumka.Cells[2, 0]
                                            := 'NÁRAMEK';
                                              gPrumka.Cells[0, 1] := 'Odolnost proti vìtru 15%';    gPrumka.Cells[1, 1] := 'Odolnost proti vìtru 15%';    gPrumka.Cells[2, 1] := 'Odolnost proti ohni 15%';
                                                gPrumka.Cells[0, 2] := 'Odolnost proti blesku 15%';   gPrumka.Cells[1, 2] := 'Odolnost proti blesku 15%';   gPrumka.Cells[2, 2] := 'Silný proti zvíøatùm 20%';
                                                  gPrumka.Cells[0, 3] := 'Odolnost proti ohni 15%';     gPrumka.Cells[1, 3] := 'Silný proti zvíøatùm 20%';    gPrumka.Cells[2, 3] := 'Silný proti ïáblu 20%';
                                                    gPrumka.Cells[0, 4] := 'Silný proti meteorùm 7%';     gPrumka.Cells[1, 4] := 'Silný proti ïáblu 20%';       gPrumka.Cells[2, 4] := 'Silný proti
                                                    bossùm 7%';
                                                      gPrumka.Cells[0, 5] := '';                            gPrumka.Cells[1, 5] := 'Kritický útok 5%';            gPrumka.Cells[2, 5] := '20% drop bonus';

                                                        gPrumka.Cells[0, 6]  := 'NÁUŠNICE';                    gPrumka.Cells[1, 6]  := 'BOTY';                        gPrumka.Cells[2, 6]  := 'ŠTÍT';
                                                          gPrumka.Cells[0, 7]  := 'Silný proti zvíøatùm 20%';    gPrumka.Cells[1, 7]  := 'Silný proti meteorùm 7%';     gPrumka.Cells[2, 7]  := 'Silný proti zvíøatùm 20%';
                                                            gPrumka.Cells[0, 8]  := 'Silný proti ïáblu 20%';       gPrumka.Cells[1, 8]  := '12% na kritický zásah';       gPrumka.Cells[2, 8]  := 'Silný proti ïáblu 20%';

                                                             gPrumka.Cells[0, 9]  := 'Silný proti meteorùm 7%';     gPrumka.Cells[1, 9]  := 'NÁHRDELNÍK';                  gPrumka.Cells[2, 9]  := 'Silný proti bossùm 7%';
                                                               gPrumka.Cells[0, 10] := 'Silný proti bossùm 7%';       gPrumka.Cells[1, 10] := 'Silný proti meteorùm 7%';     gPrumka.Cells[2, 10] := 'Kritický útok 5%';
                                                                 gPrumka.Cells[0, 11] := '20% drop bonus';              gPrumka.Cells[1, 11] := '12% na kritický zásah';       gPrumka.Cells[2, 11] := '';

                                                                   Inc(YLeft, gPrumka.Height + 20);

                                                                     // --- SCHOPKA SET (12 øádkù: 0..11) ---
                                                                       VytvorBanner(FScrollBox, LeftColX, YLeft, SetWidth, 34, CLR_TMAVE_SEDA, clWhite, 'SCHOPKA SET', 14);

                                                                        Inc(YLeft, 34);

                                                                          gSchopka := VytvorGrid(FScrollBox, LeftColX, YLeft, 3, 12, TAG_SCHOPKA);
                                                                            for i := 0 to 2 do gSchopka.ColWidths[i] := 210;
                                                                              gSchopka.DefaultRowHeight := 24;
                                                                                gSchopka.Width := SetWidth;
                                                                                  gSchopka.Height := (12 * 24) + 2;

                                                                                    gSchopka.Cells[0, 0] := 'BRNKO';                       gSchopka.Cells[1, 0] := 'HELMA';                       gSchopka.Cells[2, 0] := 'NÁRAMEK';
                                                                                      gSchopka.Cells[0, 1] := 'Odolnost proti vìtru 15%';    gSchopka.Cells[1, 1] := 'Odolnost proti vìtru 15%';    gSchopka.Cells[2, 1] := 'Odolnost proti ohni 15%';
                                                                                        gSchopka.Cells[0, 2] := 'Odolnost proti blesku 15%';   gSchopka.Cells[1, 2] :=
                                                                                        'Odolnost proti blesku 15%';   gSchopka.Cells[2, 2] := 'Silný proti zvíøatùm 20%';
                                                                                          gSchopka.Cells[0, 3] := 'Odolnost proti ohni 15%';     gSchopka.Cells[1, 3] := 'Silný proti zvíøatùm 20%';    gSchopka.Cells[2, 3] := 'Silný proti ïáblu 20%';
                                                                                            gSchopka.Cells[0, 4] := 'Silný proti meteorùm 7%';     gSchopka.Cells[1, 4] := 'Silný proti ïáblu 20%';       gSchopka.Cells[2, 4] := 'Silný proti bossùm 7%';
                                                                                              gSchopka.Cells[0, 5] := 'Rychlost kouzla 20%';         gSchopka.Cells[1, 5] := 'Silný proti bossùm 7%';       gSchopka.Cells[2, 5] := '20% drop bonus';

                                                                                                gSchopka.Cells[0, 6]  := 'NÁUŠNICE';                    gSchopka.Cells[1, 6]  :=
                                                                                                'BOTY';                        gSchopka.Cells[2, 6]  := 'ŠTÍT';
                                                                                                  gSchopka.Cells[0, 7]  := 'Silný proti zvíøatùm 20%';    gSchopka.Cells[1, 7]  := '12% na kritický zásah';       gSchopka.Cells[2, 7]  := 'Silný proti zvíøatùm 20%';
                                                                                                    gSchopka.Cells[0, 8]  := 'Silný proti ïáblu 20%';       gSchopka.Cells[1, 8]  := 'NÁHRDELNÍK';                  gSchopka.Cells[2, 8]  := 'Silný proti ïáblu 20%';
                                                                                                      gSchopka.Cells[0, 9]  := 'Silný proti meteorùm 7%';     gSchopka.Cells[1, 9]  := '12% na kritický zásah';       gSchopka.Cells[2, 9]  := 'Silný proti bossùm 7%';
                                                                                                        gSchopka.Cells[0, 10] := 'Silný proti bossùm 7%';       gSchopka.Cells[1, 10] :=
                                                                                                        '';                            gSchopka.Cells[2, 10] := 'Kritický útok 5%';
                                                                                                          gSchopka.Cells[0, 11] := '20% drop bonus';              gSchopka.Cells[1, 11] := '';                            gSchopka.Cells[2, 11] := '';

                                                                                                          *)
