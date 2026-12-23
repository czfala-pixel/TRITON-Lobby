unit tOsvicenstvi;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI,
  System.SysUtils, System.Classes, System.Math, System.IOUtils, System.JSON, System.Types,
  System.Threading, System.Net.HttpClient, System.Net.HttpClientComponent, System.Generics.Collections,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.WinXCtrls, Vcl.Clipbrd,
  Vcl.ButtonStylesAttributes, Vcl.StyledButton, Vcl.Imaging.pngimage;


const
  WM_REASSERT_TOPMOST = WM_APP + 101;


type
  TOsvEntry = record
    SourceText: string;        // původní nápověda (v okně se nezobrazuje)
    Answer: string;            // odpověď (název mapy / lokace)
    RawLower: string;          // malými písmeny S diakritikou
    SearchIndex: string;       // malými písmeny BEZ diakritiky
    RawWords: TArray<string>;  // jednotlivá slova s diakritikou
    NormWords: TArray<string>; // jednotlivá slova bez diakritiky
  end;

  TOsvForm = class(TForm)
    sbSearch: TSearchBox;
    btnRefresh: TStyledSpeedButton;
    btnOpenGitHub: TStyledSpeedButton;
    lblInfo: TLabel;
    reOdpoved: TRichEdit;
    tsStayOnTop: TToggleSwitch;
    btnCopy: TStyledButton;
    tmrDebounce: TTimer;
    btnScan: TStyledSpeedButton;
    btnClearSearch: TStyledSpeedButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure sbSearchChange(Sender: TObject);
    procedure sbSearchInvokeSearch(Sender: TObject);
    procedure sbSearchKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure tmrDebounceTimer(Sender: TObject);
    procedure tsStayOnTopClick(Sender: TObject);
    procedure btnCopyClick(Sender: TObject);
    procedure btnRefreshClick(Sender: TObject);
    procedure btnOpenGitHubClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure btnScanClick(Sender: TObject);
    procedure btnClearSearchClick(Sender: TObject);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMActivateApp(var Msg: TWMActivateApp); message WM_ACTIVATEAPP;
    procedure WMReassertTopMost(var Msg: TMessage); message WM_REASSERT_TOPMOST;
  private
    FEntries: TArray<TOsvEntry>;
    FMapCount: Integer;
    FCacheFile: string;
    FCurrentAnswer: string;
    FIsLoading: Boolean;
    FInitialRefreshDone: Boolean;
    FStayOnTop: Boolean;
    FAppliedTopMost: Boolean;
    FLastLineFontSize: Integer;
    FLastLineBold: Boolean;
    FOcrRunning: Boolean;
    procedure HandleOcrResult(ASuccess: Boolean; const AOcrText, ALang, AErrMsg: string);
    procedure CenterRichEditVertically;
    procedure AddEntry(const ASourceText, AAnswer: string);
    function ParseJsonText(const ARawText: string; out AMapCount: Integer): Integer;
    procedure LoadCache;
    procedure SaveCache(const ARawText: string);
    procedure RefreshFromWeb;
    procedure HandleDownloadResult(ASuccess: Boolean; const ARawText, AErrMsg: string);
    procedure ApplyStayOnTop;
    procedure ClearAnswerDisplay;
    procedure ShowFormattedAnswer(const AAnswer: string);
    procedure UpdateResult;
  public
  end;

var
  OsvForm: TOsvForm;

implementation

{$R *.dfm}

const
  // Zkontroluj název větve (main / master) a cestu k souboru v repozitáři
  JSON_RAW_URL  = 'https://raw.githubusercontent.com/czfala-pixel/TRITON-Lobby/main/osvicenstvi.json';
  JSON_VIEW_URL = 'https://github.com/czfala-pixel/TRITON-Lobby/blob/main/osvicenstvi.json';

function NormalizeText(const S: string; KeepDiacritics: Boolean): string;
const
  FromChars  = 'áäčďéěíĺľňóôöŕřšťúůüýž';
  ToChars    = 'aacdeeillnooorrstuuuyz';
  PunctChars = '.,!?;:()[]{}"''„“–—/\|';
var
  Src: string;
  I, P, OutLen: Integer;
  Ch: Char;
  LastWasSpace: Boolean;
begin
  Src := S.ToLower;
  SetLength(Result, Length(Src));
  OutLen := 0;
  LastWasSpace := True;

  for I := 1 to Length(Src) do
  begin
    Ch := Src[I];
    if (Ch <= ' ') or (Pos(Ch, PunctChars) > 0) then
    begin
      if not LastWasSpace then
      begin
        Inc(OutLen);
        Result[OutLen] := ' ';
        LastWasSpace := True;
      end;
    end
    else
    begin
      if not KeepDiacritics then
      begin
        P := Pos(Ch, FromChars);
        if (P > 0) and (P <= Length(ToChars)) then
          Ch := ToChars[P];
      end;
      Inc(OutLen);
      Result[OutLen] := Ch;
      LastWasSpace := False;
    end;
  end;

  if (OutLen > 0) and (Result[OutLen] = ' ') then
    Dec(OutLen);

  SetLength(Result, OutLen);
end;

function MeasureRichLineHeight(ARichEdit: TRichEdit; AFontSize: Integer;
  ABold: Boolean): Integer;
var
  DC: HDC;
  LogFont: TLogFont;
  NewFont, OldFont: HFONT;
  TM: TTextMetric;
  PPI: Integer;
begin
  DC := GetDC(ARichEdit.Handle);
  try
    PPI := GetDeviceCaps(DC, LOGPIXELSY);
    FillChar(LogFont, SizeOf(LogFont), 0);
    LogFont.lfHeight := -MulDiv(AFontSize, PPI, 72);
    if ABold then
      LogFont.lfWeight := FW_BOLD
    else
      LogFont.lfWeight := FW_NORMAL;
    StrPLCopy(LogFont.lfFaceName, ARichEdit.Font.Name, LF_FACESIZE - 1);

    NewFont := CreateFontIndirect(LogFont);
    OldFont := SelectObject(DC, NewFont);
    try
      GetTextMetrics(DC, TM);
      Result := TM.tmHeight + TM.tmExternalLeading;
    finally
      SelectObject(DC, OldFont);
      DeleteObject(NewFont);
    end;
  finally
    ReleaseDC(ARichEdit.Handle, DC);
  end;
end;

procedure TOsvForm.CenterRichEditVertically;
const
  PadX = 8;
  PadY = 6;
var
  R: TRect;
  ClientW, ClientH, LineCount, LastLineIdx, ContentH, TopPad, LastLineH: Integer;
  PtFirst, PtLast: TPoint;
begin
  if not reOdpoved.HandleAllocated then
    Exit;

  ClientW := reOdpoved.ClientWidth;
  ClientH := reOdpoved.ClientHeight;
  if (ClientW <= PadX * 2) or (ClientH <= PadY * 2) then
    Exit;

  // 1. Reset formátovacího obdélníku na plnou výšku kvůli měření od Y = 0
  R.Left := PadX;
  R.Top := 0;
  R.Right := ClientW - PadX;
  R.Bottom := Max(ClientH, 10000);
  SendMessage(reOdpoved.Handle, EM_SETRECTNP, 0, LPARAM(@R));
  SendMessage(reOdpoved.Handle, WM_VSCROLL, SB_TOP, 0);

  if reOdpoved.GetTextLen = 0 then
  begin
    R.Top := PadY;
    R.Bottom := ClientH - PadY;
    SendMessage(reOdpoved.Handle, EM_SETRECT, 0, LPARAM(@R));
    Exit;
  end;

  // 2. Změření skutečné výšky textu (funguje i při zalomení řádků)
  LineCount := SendMessage(reOdpoved.Handle, EM_GETLINECOUNT, 0, 0);
  if LineCount <= 0 then
    LineCount := 1;
  LastLineIdx := SendMessage(reOdpoved.Handle, EM_LINEINDEX, LineCount - 1, 0);
  if LastLineIdx < 0 then
    LastLineIdx := 0;

  PtFirst.X := 0;
  PtFirst.Y := 0;
  PtLast.X := 0;
  PtLast.Y := 0;
  // V Delphi 13 TRichEdit (RICHEDIT50W) přijímá EM_POSFROMCHAR ukazatel na TPoint
  SendMessage(reOdpoved.Handle, EM_POSFROMCHAR, WPARAM(@PtFirst), 0);
  SendMessage(reOdpoved.Handle, EM_POSFROMCHAR, WPARAM(@PtLast), LastLineIdx);

  LastLineH := MeasureRichLineHeight(reOdpoved, FLastLineFontSize, FLastLineBold);
  ContentH := (PtLast.Y - PtFirst.Y) + LastLineH;

  // 3. Posunutí horního okraje do svislého středu
  if ContentH < ClientH then
  begin
    TopPad := Max(PadY, (ClientH - ContentH) div 2);
    R.Top := TopPad;
    R.Bottom := ClientH;
  end
  else
  begin
    R.Top := PadY;
    R.Bottom := ClientH - PadY;
  end;

  SendMessage(reOdpoved.Handle, EM_SETRECT, 0, LPARAM(@R));
  SendMessage(reOdpoved.Handle, WM_VSCROLL, SB_TOP, 0);
end;

procedure TOsvForm.FormResize(Sender: TObject);
begin
  if Assigned(reOdpoved) and reOdpoved.HandleAllocated then
    CenterRichEditVertically;
end;

function LevenshteinDistance(const A, B: string): Integer;
var
  LenA, LenB, I, J, Cost: Integer;
  Prev, Curr, Temp: TArray<Integer>;
begin
  LenA := Length(A);
  LenB := Length(B);
  if LenA = 0 then Exit(LenB);
  if LenB = 0 then Exit(LenA);

  SetLength(Prev, LenB + 1);
  SetLength(Curr, LenB + 1);

  for J := 0 to LenB do
    Prev[J] := J;

  for I := 1 to LenA do
  begin
    Curr[0] := I;
    for J := 1 to LenB do
    begin
      if A[I] = B[J] then
        Cost := 0
      else
        Cost := 1;
      Curr[J] := Min(Min(Curr[J - 1] + 1, Prev[J] + 1), Prev[J - 1] + Cost);
    end;
    Temp := Prev;
    Prev := Curr;
    Curr := Temp;
  end;

  Result := Prev[LenB];
end;

function WordSimilarity(const A, B: string): Double;
var
  MaxLen: Integer;
begin
  MaxLen := Max(Length(A), Length(B));
  if MaxLen = 0 then
    Exit(1.0);
  Result := 1.0 - (LevenshteinDistance(A, B) / MaxLen);
end;

function ScoreEntry(const Entry: TOsvEntry; const RawQuery, NormQuery: string;
  const QRawTokens, QNormTokens: TArray<string>): Double;
var
  I, J, HitCount, EntryHitCount, DiacriticHits: Integer;
  QTok, QRawTok, SWord: string;
  BestTokScore, SumScore, Sim, EntryCoverage: Double;
  HasDiacritic, BestRawMatch: Boolean;
begin
  Result := 0.0;
  if (NormQuery = '') or (Length(QNormTokens) = 0) or (Length(Entry.NormWords) = 0) then
    Exit;

  // 1. Přesná shoda celého textu (s diakritikou má přednost)
  if Entry.RawLower = RawQuery then
    Exit(10000.0);
  if Entry.SearchIndex = NormQuery then
    Exit(9000.0);

  // 2. OCR obsahuje CELOU nápovědu z JSONu (ignoruje okolní texty, nadpis i souřadnice)
  if Pos(Entry.SearchIndex, NormQuery) > 0 then
  begin
    Result := 8500.0 + (Length(Entry.SearchIndex) / Max(1, Length(NormQuery))) * 400.0;
    if Pos(Entry.RawLower, RawQuery) > 0 then
      Result := Result + 400.0;
    Exit;
  end;

  // 3. Zdrojový text začíná hledaným výrazem (ruční psaní)
  if Entry.SearchIndex.StartsWith(NormQuery) then
  begin
    Result := 7000.0 + (Length(NormQuery) / Max(1, Length(Entry.SearchIndex))) * 500.0;
    if Entry.RawLower.StartsWith(RawQuery) then
      Result := Result + 400.0;
    Exit;
  end;

  // 4. Celý hledaný výraz je souvislou součástí textu
  if Pos(NormQuery, Entry.SearchIndex) > 0 then
  begin
    Result := 5500.0 + (Length(NormQuery) / Max(1, Length(Entry.SearchIndex))) * 500.0;
    if Pos(RawQuery, Entry.RawLower) > 0 then
      Result := Result + 400.0;
    Exit;
  end;

  // 5. Pokrytí slov JSON -> OCR (ideální pro dlouhé OCR výřezy s překlepy a šumem)
  EntryHitCount := 0;
  SumScore := 0.0;
  for J := 0 to High(Entry.NormWords) do
  begin
    SWord := Entry.NormWords[J];
    BestTokScore := 0.0;
    for I := 0 to High(QNormTokens) do
    begin
      QTok := QNormTokens[I];
      if QTok = SWord then
      begin
        BestTokScore := 1.0;
        Break;
      end
      else if (Length(SWord) >= 3) and (Abs(Length(SWord) - Length(QTok)) <= 2) then
      begin
        Sim := WordSimilarity(SWord, QTok);
        // Tolerance pro OCR překlepy (0.72 = 72 % podobnost slova)
        if (Sim >= 0.72) and (Sim * 0.85 > BestTokScore) then
          BestTokScore := Sim * 0.85;
      end;
    end;
    if BestTokScore > 0.0 then
    begin
      Inc(EntryHitCount);
      SumScore := SumScore + BestTokScore;
    end;
  end;

  EntryCoverage := EntryHitCount / Length(Entry.NormWords);
  // Pokud OCR obsahuje alespoň 65 % slov konkrétní nápovědy z osvicenstvi.json
  if (Length(Entry.NormWords) >= 3) and (EntryCoverage >= 0.65) then
  begin
    Result := 6000.0 + EntryCoverage * 1500.0 + (SumScore / Length(Entry.NormWords)) * 500.0;
    Exit;
  end;

  // 6. Klasické porovnání po slovech (dotaz -> JSON) pro ruční psaní na přeskáčku
  HitCount := 0;
  DiacriticHits := 0;
  SumScore := 0.0;

  for I := 0 to High(QNormTokens) do
  begin
    QTok := QNormTokens[I];
    if I <= High(QRawTokens) then
      QRawTok := QRawTokens[I]
    else
      QRawTok := QTok;

    HasDiacritic := (QRawTok <> QTok);
    BestTokScore := 0.0;
    BestRawMatch := False;

    for J := 0 to High(Entry.NormWords) do
    begin
      SWord := Entry.NormWords[J];
      if SWord = QTok then
      begin
        if BestTokScore < 1.0 then
        begin
          BestTokScore := 1.0;
          BestRawMatch := HasDiacritic and (J <= High(Entry.RawWords)) and
            (Entry.RawWords[J] = QRawTok);
        end
        else if HasDiacritic and (not BestRawMatch) and (J <= High(Entry.RawWords)) and
          (Entry.RawWords[J] = QRawTok) then
          BestRawMatch := True;

        if (not HasDiacritic) or BestRawMatch then
          Break;
      end
      else if SWord.StartsWith(QTok) then
      begin
        if BestTokScore < 0.85 then
        begin
          BestTokScore := 0.85;
          BestRawMatch := HasDiacritic and (J <= High(Entry.RawWords)) and
            Entry.RawWords[J].StartsWith(QRawTok);
        end
        else if (BestTokScore = 0.85) and HasDiacritic and (not BestRawMatch) and
          (J <= High(Entry.RawWords)) and Entry.RawWords[J].StartsWith(QRawTok) then
          BestRawMatch := True;
      end
      else if (Length(QTok) >= 3) and (Abs(Length(SWord) - Length(QTok)) <= 2) then
      begin
        Sim := WordSimilarity(QTok, SWord);
        if (Sim >= 0.70) and (Sim * 0.70 > BestTokScore) then
        begin
          BestTokScore := Sim * 0.70;
          BestRawMatch := False;
        end;
      end
      else if (Length(QTok) >= 3) and (Pos(QTok, SWord) > 0) then
      begin
        if BestTokScore < 0.60 then
        begin
          BestTokScore := 0.60;
          BestRawMatch := False;
        end;
      end;
    end;

    if BestTokScore > 0.0 then
    begin
      Inc(HitCount);
      SumScore := SumScore + BestTokScore;
      if BestRawMatch then
        Inc(DiacriticHits);
    end;
  end;

  if HitCount = Length(QNormTokens) then
  begin
    Result := 2500.0 + (SumScore / Length(QNormTokens)) * 1800.0
      + (SumScore / Max(1, Length(Entry.NormWords))) * 400.0
      + DiacriticHits * 60.0;
    Exit;
  end;

  if (Length(QNormTokens) >= 2) and (HitCount > 0) and
     ((HitCount / Length(QNormTokens)) >= 0.5) then
  begin
    Result := 800.0 + (SumScore / Length(QNormTokens)) * 1400.0
      + DiacriticHits * 40.0;
    Exit;
  end;

  // 7. Záložní porovnání celého řetězce
  if Length(NormQuery) >= 4 then
  begin
    Sim := WordSimilarity(NormQuery, Entry.SearchIndex);
    if Sim >= 0.55 then
      Result := Sim * 500.0;
  end;
end;

function TryGetJsonText(AObj: TJSONObject; const AKey: string; out AValue: string): Boolean;
var
  V: TJSONValue;
begin
  AValue := '';
  V := AObj.GetValue(AKey);
  Result := Assigned(V) and (not (V is TJSONNull)) and
    (not (V is TJSONObject)) and (not (V is TJSONArray));
  if Result then
    AValue := V.Value;
end;

procedure AppendRichRun(ARichEdit: TRichEdit; const AText: string;
  ASize: Integer; ABold: Boolean; AColor: TColor);
begin
  if AText = '' then
    Exit;
  ARichEdit.SelStart := ARichEdit.GetTextLen;
  ARichEdit.SelLength := 0;
  ARichEdit.SelAttributes.Size := ASize;
  if ABold then
    ARichEdit.SelAttributes.Style := [fsBold]
  else
    ARichEdit.SelAttributes.Style := [];
  ARichEdit.SelAttributes.Color := AColor;
  ARichEdit.SelText := AText;
end;

procedure AppendRichLine(ARichEdit: TRichEdit; const ALine: string;
  ABaseSize: Integer; ABaseBold: Boolean; ABaseColor, ABoldColor: TColor;
  AAddBreak: Boolean);
var
  Rest, Chunk: string;
  StartPos, EndPos: Integer;
begin
  Rest := ALine;
  while Rest <> '' do
  begin
    StartPos := Pos('**', Rest);
    if StartPos = 0 then
    begin
      AppendRichRun(ARichEdit, Rest, ABaseSize, ABaseBold, ABaseColor);
      Break;
    end;

    if StartPos > 1 then
      AppendRichRun(ARichEdit, Copy(Rest, 1, StartPos - 1),
        ABaseSize, ABaseBold, ABaseColor);

    Delete(Rest, 1, StartPos + 1);
    EndPos := Pos('**', Rest);
    if EndPos = 0 then
    begin
      AppendRichRun(ARichEdit, '**' + Rest, ABaseSize, ABaseBold, ABaseColor);
      Break;
    end;

    Chunk := Copy(Rest, 1, EndPos - 1);
    AppendRichRun(ARichEdit, Chunk, ABaseSize, True, ABoldColor);
    Delete(Rest, 1, EndPos + 1);
  end;

  if AAddBreak then
    AppendRichRun(ARichEdit, sLineBreak, ABaseSize, False, ABaseColor);
end;

function GetAdaptiveAccentColor(ARichEdit: TRichEdit): TColor;
var
  Bg: COLORREF;
  Luma: Integer;
begin
  Bg := ColorToRGB(ARichEdit.Color);
  Luma := (Integer(GetRValue(Bg)) * 299 + Integer(GetGValue(Bg)) * 587 +
           Integer(GetBValue(Bg)) * 114) div 1000;
  if Luma < 128 then
    Result := RGB(110, 195, 255) // světle modrá na tmavém pozadí
  else
    Result := RGB(15, 76, 129);  // tmavě modrá na světlém pozadí
end;

// Samostatná procedura neuchovává Self -> bezpečná i při zavření okna během stahování
procedure DownloadJsonAsync(const AUrl: string);
begin
  TTask.Run(
    procedure
    var
      Http: TNetHTTPClient;
      Resp: IHTTPResponse;
      RawText, ErrMsg: string;
      Ok: Boolean;
    begin
      Ok := False;
      RawText := '';
      ErrMsg := '';
      try
        Http := TNetHTTPClient.Create(nil);
        try
          Http.HandleRedirects := True;
          Http.ConnectionTimeout := 10000;
          Http.ResponseTimeout := 20000;
          Http.UserAgent := 'TRITON-Lobby';
          Http.CustomHeaders['Cache-Control'] := 'no-cache';
          Resp := Http.Get(AUrl);
          if Assigned(Resp) and (Resp.StatusCode = 200) then
          begin
            RawText := Resp.ContentAsString(TEncoding.UTF8);
            Ok := True;
          end
          else if Assigned(Resp) then
            ErrMsg := Format('HTTP %d (%s)', [Resp.StatusCode, Resp.StatusText])
          else
            ErrMsg := 'Žádná odpověď ze serveru.';
        finally
          Http.Free;
        end;
      except
        on E: Exception do
          ErrMsg := E.Message;
      end;

      TThread.Queue(nil,
        procedure
        begin
          if Assigned(OsvForm) and (not (csDestroying in OsvForm.ComponentState)) then
            OsvForm.HandleDownloadResult(Ok, RawText, ErrMsg);
        end);
    end);
end;

procedure TOsvForm.AddEntry(const ASourceText, AAnswer: string);
var
  Idx: Integer;
begin
  if Trim(ASourceText) = '' then
    Exit;

  Idx := Length(FEntries);
  SetLength(FEntries, Idx + 1);
  FEntries[Idx].SourceText := ASourceText;
  FEntries[Idx].Answer := AAnswer;
  FEntries[Idx].RawLower := NormalizeText(ASourceText, True);
  FEntries[Idx].SearchIndex := NormalizeText(ASourceText, False);
  FEntries[Idx].RawWords := FEntries[Idx].RawLower.Split([' '], TStringSplitOptions.ExcludeEmpty);
  FEntries[Idx].NormWords := FEntries[Idx].SearchIndex.Split([' '], TStringSplitOptions.ExcludeEmpty);
end;

function TOsvForm.ParseJsonText(const ARawText: string; out AMapCount: Integer): Integer;
var
  CleanText, Q, A, AliasText: string;
  Root, ItemsVal, ItemVal, AliasVal, AliasItem: TJSONValue;
  Arr, AliasArr: TJSONArray;
  Obj: TJSONObject;
  I, J, AddedForItem: Integer;
begin
  Result := 0;
  AMapCount := 0;
  SetLength(FEntries, 0);

  // Odstranění případného UTF-8 BOM
  if (Length(ARawText) > 0) and (ARawText[1] = #$FEFF) then
    CleanText := Copy(ARawText, 2, MaxInt)
  else
    CleanText := ARawText;

  CleanText := Trim(CleanText);
  if CleanText = '' then
    Exit;

  Root := TJSONObject.ParseJSONValue(CleanText);
  if not Assigned(Root) then
    Exit(-1); // syntaktická chyba v JSONu

  try
    Arr := nil;
    if Root is TJSONArray then
      Arr := TJSONArray(Root)
    else if Root is TJSONObject then
    begin
      ItemsVal := TJSONObject(Root).GetValue('polozky');
      if not Assigned(ItemsVal) then
        ItemsVal := TJSONObject(Root).GetValue('items');
      if ItemsVal is TJSONArray then
        Arr := TJSONArray(ItemsVal);
    end;

    if not Assigned(Arr) then
      Exit(-1);

    for I := 0 to Arr.Count - 1 do
    begin
      ItemVal := Arr.Items[I];
      if not (ItemVal is TJSONObject) then
        Continue;

      Obj := TJSONObject(ItemVal);
      if not TryGetJsonText(Obj, 'otazka', Q) then
        TryGetJsonText(Obj, 'question', Q);
      if not TryGetJsonText(Obj, 'odpoved', A) then
        TryGetJsonText(Obj, 'answer', A);

      Q := Trim(Q);
      A := Trim(AdjustLineBreaks(A, tlbsCRLF));
      if A = '' then
        Continue;

      AddedForItem := 0;
      if Q <> '' then
      begin
        AddEntry(Q, A);
        Inc(Result);
        Inc(AddedForItem);
      end;

      // Volitelné alternativní nápovědy v poli "aliasy"
      AliasVal := Obj.GetValue('aliasy');
      if AliasVal is TJSONArray then
      begin
        AliasArr := TJSONArray(AliasVal);
        for J := 0 to AliasArr.Count - 1 do
        begin
          AliasItem := AliasArr.Items[J];
          if (AliasItem is TJSONString) or (AliasItem is TJSONNumber) then
          begin
            AliasText := Trim(AliasItem.Value);
            if AliasText <> '' then
            begin
              AddEntry(AliasText, A);
              Inc(Result);
              Inc(AddedForItem);
            end;
          end;
        end;
      end;

      if AddedForItem > 0 then
        Inc(AMapCount);
    end;
  finally
    Root.Free;
  end;
end;

procedure TOsvForm.LoadCache;
var
  CachedText: string;
  LoadedCount, LoadedMaps: Integer;
begin
  if (FCacheFile = '') or (not TFile.Exists(FCacheFile)) then
    Exit;

  try
    CachedText := TFile.ReadAllText(FCacheFile, TEncoding.UTF8);
    LoadedCount := ParseJsonText(CachedText, LoadedMaps);
    if LoadedCount > 0 then
    begin
      FMapCount := LoadedMaps;
      lblInfo.Caption := Format('Načtena lokální kopie (%d položek, %d nápověd).',
        [FMapCount, LoadedCount]);
    end
    else
    begin
      SetLength(FEntries, 0);
      FMapCount := 0;
    end;
  except
    // Poškozenou nebo nedostupnou cache přeskočíme
    SetLength(FEntries, 0);
    FMapCount := 0;
  end;
end;

procedure TOsvForm.SaveCache(const ARawText: string);
begin
  if FCacheFile = '' then
    Exit;
  try
    ForceDirectories(ExtractFilePath(FCacheFile));
    TFile.WriteAllText(FCacheFile, ARawText, TEncoding.UTF8);
  except
  end;
end;

procedure TOsvForm.RefreshFromWeb;
begin
  if FIsLoading then
    Exit;

  FIsLoading := True;
  btnRefresh.Enabled := False;
  lblInfo.Caption := 'Aktualizuji data z GitHubu...';
  DownloadJsonAsync(JSON_RAW_URL);
end;

procedure TOsvForm.HandleDownloadResult(ASuccess: Boolean; const ARawText, AErrMsg: string);
var
  NewCount, NewMaps, BackupMapCount: Integer;
  BackupEntries: TArray<TOsvEntry>;
begin
  FIsLoading := False;
  btnRefresh.Enabled := True;

  if not ASuccess then
  begin
    if Length(FEntries) > 0 then
      lblInfo.Caption := Format('Offline režim (%d položek, %d nápověd). Chyba: %s',
        [FMapCount, Length(FEntries), AErrMsg])
    else
      lblInfo.Caption := Format('Nepodařilo se stáhnout JSON (%s).', [AErrMsg]);
    Exit;
  end;

  BackupEntries := FEntries;
  BackupMapCount := FMapCount;
  NewCount := ParseJsonText(ARawText, NewMaps);

  if NewCount > 0 then
  begin
    FMapCount := NewMaps;
    SaveCache(ARawText);
    lblInfo.Caption := Format('Aktualizováno (%d položek, %d nápověd).',
      [FMapCount, NewCount]);
    FCurrentAnswer := ''; // vynutí překreslení odpovědi
    if Trim(sbSearch.Text) <> '' then
      UpdateResult;
  end
  else if NewCount = -1 then
  begin
    FEntries := BackupEntries;
    FMapCount := BackupMapCount;
    lblInfo.Caption := 'Stažený soubor není platný JSON (zkontroluj čárky a uvozovky).';
  end
  else
  begin
    FEntries := BackupEntries;
    FMapCount := BackupMapCount;
    lblInfo.Caption := 'JSON neobsahuje žádné platné položky.';
  end;
end;

procedure TOsvForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  if FStayOnTop then
  begin
    // Při zapnutém Nahoře odpojí okno od Lobby -> zůstane nad hrami i po minimalizaci Lobby
    Params.WndParent := 0;
    Params.ExStyle := Params.ExStyle or WS_EX_TOPMOST;
  end
  else
  begin
    // Při vypnutém Nahoře zůstane svázané s Lobby -> vždy se otevře nad ním
    Params.ExStyle := Params.ExStyle and (not WS_EX_TOPMOST);
    if Assigned(Application.MainForm) and (Application.MainForm <> Self) and
       (not (csDestroying in Application.MainForm.ComponentState)) and
       Application.MainForm.HandleAllocated then
      Params.WndParent := Application.MainForm.Handle;
  end;
end;

procedure TOsvForm.ApplyStayOnTop;
begin
  FStayOnTop := (tsStayOnTop.State = tssOn);
  if (not HandleAllocated) or (not Visible) then
    Exit;

  // Odloží změnu handle až po dokončení události OnClick na TToggleSwitch
  PostMessage(Handle, WM_REASSERT_TOPMOST, 0, 0);
end;

procedure TOsvForm.WMActivateApp(var Msg: TWMActivateApp);
begin
  inherited;
  // Po přepnutí do jiného programu/hry znovu potvrdí TOPMOST bez ztráty fokusu
  if (not Msg.Active) and FStayOnTop and Visible then
    PostMessage(Handle, WM_REASSERT_TOPMOST, 0, 0);
end;

procedure TOsvForm.WMReassertTopMost(var Msg: TMessage);
var
  SavedAnswer: string;
  InsertAfter: HWND;
begin
  if (csDestroying in ComponentState) or (csRecreating in ControlState) then
    Exit;
  if (not HandleAllocated) or (not Visible) then
    Exit;

  if FStayOnTop <> FAppliedTopMost then
  begin
    FAppliedTopMost := FStayOnTop;
    SavedAnswer := FCurrentAnswer;

    RecreateWnd;
    if not HandleAllocated then
      Exit;

    // RecreateWnd resetuje EM_SETRECT v TRichEdit -> znovu naformátujeme a vycentrujeme
    reOdpoved.HandleNeeded;
    if SavedAnswer <> '' then
    begin
      FCurrentAnswer := '';
      ShowFormattedAnswer(SavedAnswer);
    end
    else
      CenterRichEditVertically;
  end;

  if FStayOnTop then
    InsertAfter := HWND_TOPMOST
  else
    InsertAfter := HWND_TOP;

  SetWindowPos(Handle, InsertAfter, 0, 0, 0, 0,
    SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
end;

procedure TOsvForm.ClearAnswerDisplay;
begin
  FCurrentAnswer := '';
  btnCopy.Enabled := False;
  reOdpoved.ReadOnly := False;
  reOdpoved.Lines.BeginUpdate;
  try
    reOdpoved.Clear;
  finally
    reOdpoved.Lines.EndUpdate;
    reOdpoved.ReadOnly := True;
  end;
end;

procedure TOsvForm.ShowFormattedAnswer(const AAnswer: string);
var
  SL: TStringList;
  I: Integer;
  BaseColor, AccentColor: TColor;
begin
  if AAnswer = FCurrentAnswer then
    Exit;

  FCurrentAnswer := AAnswer;
  // Pokud jsi btnCopy z formuláře odstranil, následující řádek vynech
  // btnCopy.Enabled := (AAnswer <> '');

  BaseColor := reOdpoved.Font.Color;
  AccentColor := GetAdaptiveAccentColor(reOdpoved);

  SL := TStringList.Create;
  reOdpoved.ReadOnly := False;
  reOdpoved.Lines.BeginUpdate;
  try
    reOdpoved.Clear;
    reOdpoved.Paragraph.Alignment := taCenter;
    SL.Text := AAnswer;

    if SL.Count = 1 then
    begin
      FLastLineFontSize := 15;
      FLastLineBold := True;
      AppendRichLine(reOdpoved, SL[0], 15, True, AccentColor, AccentColor, False);
    end
    else
    begin
      FLastLineFontSize := 11;
      FLastLineBold := False;
      for I := 0 to SL.Count - 1 do
      begin
        if I = 0 then
          AppendRichLine(reOdpoved, SL[I], 13, True, AccentColor, AccentColor,
            I < SL.Count - 1)
        else
          AppendRichLine(reOdpoved, SL[I], 11, False, BaseColor, AccentColor,
            I < SL.Count - 1);
      end;
    end;

    reOdpoved.SelectAll;
    reOdpoved.Paragraph.Alignment := taCenter;
    reOdpoved.SelStart := 0;
    reOdpoved.SelLength := 0;
  finally
    reOdpoved.Lines.EndUpdate;
    reOdpoved.ReadOnly := True;
    SL.Free;
  end;

  CenterRichEditVertically;
end;

procedure TOsvForm.UpdateResult;
var
  RawQuery, NormQuery: string;
  QRawTokens, QNormTokens: TArray<string>;
  I, BestIdx: Integer;
  Score, BestScore: Double;
begin
  RawQuery := NormalizeText(sbSearch.Text, True);
  NormQuery := NormalizeText(sbSearch.Text, False);

  if NormQuery = '' then
  begin
    ClearAnswerDisplay;
    if Length(FEntries) > 0 then
      lblInfo.Caption := Format('Zadej hledaný text (%d položek, %d nápověd).',
        [FMapCount, Length(FEntries)])
    else
      lblInfo.Caption := 'Žádná data. Klikni na Obnovit pro stažení z GitHubu.';
    Exit;
  end;

  if Length(FEntries) = 0 then
  begin
    ClearAnswerDisplay;
    lblInfo.Caption := 'Žádná data k vyhledávání. Klikni na Obnovit.';
    Exit;
  end;

  QRawTokens := RawQuery.Split([' '], TStringSplitOptions.ExcludeEmpty);
  QNormTokens := NormQuery.Split([' '], TStringSplitOptions.ExcludeEmpty);

  BestIdx := -1;
  BestScore := 0.0;

  for I := 0 to High(FEntries) do
  begin
    Score := ScoreEntry(FEntries[I], RawQuery, NormQuery, QRawTokens, QNormTokens);
    if Score > BestScore then
    begin
      BestScore := Score;
      BestIdx := I;
    end;
  end;

  if BestIdx = -1 then
  begin
    ClearAnswerDisplay;
    lblInfo.Caption := 'Žádná shoda.';
    Exit;
  end;

  ShowFormattedAnswer(FEntries[BestIdx].Answer);

  if BestScore >= 9000.0 then
    lblInfo.Caption := 'Přesná shoda.'
  else if BestScore >= 5500.0 then
    lblInfo.Caption := 'Nejlepší shoda.'
  else if BestScore >= 2500.0 then
    lblInfo.Caption := 'Nejlepší shoda (víceslovná).'
  else
    lblInfo.Caption := 'Nejpodobnější shoda.';
end;

procedure TOsvForm.FormCreate(Sender: TObject);
begin
  FCacheFile := TPath.Combine(TPath.Combine(TPath.GetHomePath, 'TRITON-Lobby'), 'osvicenstvi_cache.json');
  sbSearch.TextHint := 'Začni psát (s diakritikou i bez)...';
  btnRefresh.Hint := 'Stáhnout aktuální data z GitHubu';
  btnOpenGitHub.Caption := 'GitHub';
  btnOpenGitHub.Hint := 'Otevřít osvicenstvi.json na GitHubu';
  reOdpoved.PlainText := False;
  tmrDebounce.Enabled := False;
  tmrDebounce.Interval := 120;
  btnClearSearch.Visible := False;

  tsStayOnTop.StateCaptions.CaptionOn := 'Nahoře: ZAP';
  tsStayOnTop.StateCaptions.CaptionOff := 'Nahoře: VYP';
  tsStayOnTop.State := tssOff;

  FLastLineFontSize := 15;
  FLastLineBold := True;
  FStayOnTop := False;
  FAppliedTopMost := False;

  ClearAnswerDisplay;
  lblInfo.Caption := 'Připravuji data...';
  LoadCache;
end;

procedure TOsvForm.FormShow(Sender: TObject);
begin
  FStayOnTop := (tsStayOnTop.State = tssOn);
  if FStayOnTop <> FAppliedTopMost then
    PostMessage(Handle, WM_REASSERT_TOPMOST, 0, 0)
  else if FStayOnTop then
    SetWindowPos(Handle, HWND_TOPMOST, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);

  // Pokud v FormShow spouštíš první načtení JSONu, nech tento blok:
  if not FInitialRefreshDone then
  begin
    FInitialRefreshDone := True;
    RefreshFromWeb;
  end;
end;

procedure TOsvForm.FormDestroy(Sender: TObject);
begin
  tmrDebounce.Enabled := False;
  if OsvForm = Self then
    OsvForm := nil;
end;

procedure TOsvForm.sbSearchChange(Sender: TObject);
begin
  tmrDebounce.Enabled := False;
  if Trim(sbSearch.Text) = '' then
    UpdateResult
  else
    tmrDebounce.Enabled := True;
end;

procedure TOsvForm.sbSearchInvokeSearch(Sender: TObject);
begin
  tmrDebounce.Enabled := False;
  UpdateResult;
end;

procedure TOsvForm.sbSearchKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    sbSearch.Text := '';
    tmrDebounce.Enabled := False;
    UpdateResult;
    Key := 0;
  end;
end;

procedure TOsvForm.tmrDebounceTimer(Sender: TObject);
begin
  tmrDebounce.Enabled := False;
  UpdateResult;
end;

procedure TOsvForm.tsStayOnTopClick(Sender: TObject);
begin
  ApplyStayOnTop;
end;

procedure TOsvForm.btnCopyClick(Sender: TObject);
begin
  if FCurrentAnswer <> '' then
  begin
    Clipboard.AsText := StringReplace(FCurrentAnswer, '**', '', [rfReplaceAll]);
    lblInfo.Caption := 'Odpověď zkopírována do schránky.';
  end;
end;

procedure TOsvForm.btnRefreshClick(Sender: TObject);
begin
  RefreshFromWeb;
end;

type
  // Bezrámečkový overlay pro výběr oblasti s vlastním trvalým bufferem (bez blikání)
  TOcrOverlayForm = class(TForm)
  private
    FScreenBmp: TBitmap;
    FDarkBmp: TBitmap;
    FBufferBmp: TBitmap;
    FDeskLeft: Integer;
    FDeskTop: Integer;
    FDeskWidth: Integer;
    FDeskHeight: Integer;
    FDragging: Boolean;
    FStartPt: TPoint;
    FEndPt: TPoint;
    FLastSel: TRect;
    FHintRect: TRect;
    FSelection: TRect;
    function NormalizedSelection(const P1, P2: TPoint): TRect;
    procedure DrawHintBar(ACanvas: TCanvas);
    procedure UpdateSelectionRegion(const ANewSel: TRect);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMEraseBkgnd(var Msg: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Msg: TWMPaint); message WM_PAINT;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    destructor Destroy; override;
    procedure CaptureDesktop;
    function BuildCroppedBitmap: TBitmap;
  end;

constructor TOcrOverlayForm.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  Scaled := False;
  Position := poDesigned;
  BorderStyle := bsNone;
  Cursor := crCross;
  DoubleBuffered := False; // místo VCL double-bufferingu používáme trvalý FBufferBmp
  ControlStyle := ControlStyle + [csOpaque];
  StyleElements := [];     // VCL styly nebudou zasahovat do rámu ani pozadí overlaye
  KeyPreview := True;
  Color := clBlack;
  SetRectEmpty(FLastSel);
  SetRectEmpty(FHintRect);
  SetRectEmpty(FSelection);
end;

destructor TOcrOverlayForm.Destroy;
begin
  FBufferBmp.Free;
  FDarkBmp.Free;
  FScreenBmp.Free;
  inherited;
end;

procedure TOcrOverlayForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WndParent := 0;
  Params.Style := Params.Style or WS_CLIPCHILDREN or WS_CLIPSIBLINGS;
  Params.ExStyle := Params.ExStyle or WS_EX_TOPMOST or WS_EX_TOOLWINDOW;
end;

function TOcrOverlayForm.NormalizedSelection(const P1, P2: TPoint): TRect;
begin
  Result.Left := EnsureRange(Min(P1.X, P2.X), 0, FDeskWidth);
  Result.Top := EnsureRange(Min(P1.Y, P2.Y), 0, FDeskHeight);
  Result.Right := EnsureRange(Max(P1.X, P2.X), 0, FDeskWidth);
  Result.Bottom := EnsureRange(Max(P1.Y, P2.Y), 0, FDeskHeight);
end;

procedure TOcrOverlayForm.DrawHintBar(ACanvas: TCanvas);
const
  HintText = 'Táhni myší přes text  •  Pravé tlačítko / Esc = zrušit';
var
  TW, TH, BaseX, BaseY: Integer;
begin
  ACanvas.Font.Name := 'Segoe UI';
  ACanvas.Font.Size := 10;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clWhite;
  TW := ACanvas.TextWidth(HintText);
  TH := ACanvas.TextHeight(HintText);
  BaseX := -FDeskLeft + 18;
  BaseY := -FDeskTop + 18;
  FHintRect := Rect(BaseX, BaseY, BaseX + TW + 24, BaseY + TH + 14);

  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGB(25, 30, 38);
  ACanvas.Pen.Color := RGB(0, 174, 255);
  ACanvas.Pen.Width := 1;
  ACanvas.RoundRect(FHintRect.Left, FHintRect.Top,
    FHintRect.Right, FHintRect.Bottom, 8, 8);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(FHintRect.Left + 12, FHintRect.Top + 7, HintText);
end;

procedure TOcrOverlayForm.CaptureDesktop;
var
  ScreenDC: HDC;
  X, Y: Integer;
  SrcPx, DstPx: PRGBQuad;
begin
  FDeskLeft := GetSystemMetrics(SM_XVIRTUALSCREEN);
  FDeskTop := GetSystemMetrics(SM_YVIRTUALSCREEN);
  FDeskWidth := GetSystemMetrics(SM_CXVIRTUALSCREEN);
  FDeskHeight := GetSystemMetrics(SM_CYVIRTUALSCREEN);
  if (FDeskWidth <= 0) or (FDeskHeight <= 0) then
  begin
    FDeskLeft := 0;
    FDeskTop := 0;
    FDeskWidth := Screen.Width;
    FDeskHeight := Screen.Height;
  end;

  FreeAndNil(FScreenBmp);
  FreeAndNil(FDarkBmp);
  FreeAndNil(FBufferBmp);

  FScreenBmp := TBitmap.Create;
  FScreenBmp.PixelFormat := pf32bit;
  FScreenBmp.SetSize(FDeskWidth, FDeskHeight);

  ScreenDC := GetDC(0);
  try
    BitBlt(FScreenBmp.Canvas.Handle, 0, 0, FDeskWidth, FDeskHeight,
      ScreenDC, FDeskLeft, FDeskTop, SRCCOPY);
  finally
    ReleaseDC(0, ScreenDC);
  end;

  // Ztmavená kopie obrazovky
  FDarkBmp := TBitmap.Create;
  FDarkBmp.PixelFormat := pf32bit;
  FDarkBmp.SetSize(FDeskWidth, FDeskHeight);

  for Y := 0 to FDeskHeight - 1 do
  begin
    SrcPx := PRGBQuad(FScreenBmp.ScanLine[Y]);
    DstPx := PRGBQuad(FDarkBmp.ScanLine[Y]);
    for X := 0 to FDeskWidth - 1 do
    begin
      DstPx.rgbBlue := Byte((Integer(SrcPx.rgbBlue) * 140) shr 8);
      DstPx.rgbGreen := Byte((Integer(SrcPx.rgbGreen) * 140) shr 8);
      DstPx.rgbRed := Byte((Integer(SrcPx.rgbRed) * 140) shr 8);
      DstPx.rgbReserved := 255;
      Inc(SrcPx);
      Inc(DstPx);
    end;
  end;

  // Trvalý paměťový buffer s předkresleným pozadím i nápovědní lištou
  FBufferBmp := TBitmap.Create;
  FBufferBmp.PixelFormat := pf32bit;
  FBufferBmp.SetSize(FDeskWidth, FDeskHeight);
  BitBlt(FBufferBmp.Canvas.Handle, 0, 0, FDeskWidth, FDeskHeight,
    FDarkBmp.Canvas.Handle, 0, 0, SRCCOPY);
  DrawHintBar(FBufferBmp.Canvas);

  SetRectEmpty(FLastSel);
  SetBounds(FDeskLeft, FDeskTop, FDeskWidth, FDeskHeight);
end;

procedure TOcrOverlayForm.UpdateSelectionRegion(const ANewSel: TRect);
var
  FullRect, PrevDirty, CurrDirty, Dirty, VisSel, HintDirty, Dummy: TRect;
begin
  if (not Assigned(FBufferBmp)) or (not Assigned(FDarkBmp)) or (not Assigned(FScreenBmp)) then
    Exit;

  if EqualRect(ANewSel, FLastSel) then
    Exit;

  FullRect := Rect(0, 0, FDeskWidth, FDeskHeight);

  if not IsRectEmpty(FLastSel) then
  begin
    PrevDirty := FLastSel;
    InflateRect(PrevDirty, 4, 4);
    IntersectRect(PrevDirty, PrevDirty, FullRect);
  end
  else
    SetRectEmpty(PrevDirty);

  if not IsRectEmpty(ANewSel) then
  begin
    CurrDirty := ANewSel;
    InflateRect(CurrDirty, 4, 4);
    IntersectRect(CurrDirty, CurrDirty, FullRect);
  end
  else
    SetRectEmpty(CurrDirty);

  if IsRectEmpty(PrevDirty) then
    Dirty := CurrDirty
  else if IsRectEmpty(CurrDirty) then
    Dirty := PrevDirty
  else
    UnionRect(Dirty, PrevDirty, CurrDirty);

  FLastSel := ANewSel;

  if IsRectEmpty(Dirty) then
    Exit;

  // 1. Obnovit pouze změněný pruh/oblast ze ztmaveného pozadí
  BitBlt(FBufferBmp.Canvas.Handle,
    Dirty.Left, Dirty.Top, Dirty.Right - Dirty.Left, Dirty.Bottom - Dirty.Top,
    FDarkBmp.Canvas.Handle, Dirty.Left, Dirty.Top, SRCCOPY);

  // 2. Do bufferu zkopírovat ostrý výřez a nakreslit modrý rámeček
  if (ANewSel.Right > ANewSel.Left) and (ANewSel.Bottom > ANewSel.Top) then
  begin
    if IntersectRect(VisSel, ANewSel, Dirty) then
      BitBlt(FBufferBmp.Canvas.Handle,
        VisSel.Left, VisSel.Top, VisSel.Right - VisSel.Left, VisSel.Bottom - VisSel.Top,
        FScreenBmp.Canvas.Handle, VisSel.Left, VisSel.Top, SRCCOPY);

    FBufferBmp.Canvas.Pen.Color := RGB(0, 174, 255);
    FBufferBmp.Canvas.Pen.Width := 2;
    FBufferBmp.Canvas.Brush.Style := bsClear;
    FBufferBmp.Canvas.Rectangle(ANewSel);
  end;

  // 3. Pokud výběr zasahuje do nápovědní lišty, vykreslit ji navrch
  HintDirty := FHintRect;
  InflateRect(HintDirty, 2, 2);
  if IntersectRect(Dummy, Dirty, HintDirty) then
    DrawHintBar(FBufferBmp.Canvas);

  // 4. Aktualizovat na obrazovce jen Dirty oblast bez mazání pozadí (False)
  if HandleAllocated then
    InvalidateRect(Handle, @Dirty, False);
end;

function TOcrOverlayForm.BuildCroppedBitmap: TBitmap;
begin
  Result := TBitmap.Create;
  Result.PixelFormat := pf24bit;
  Result.SetSize(FSelection.Width, FSelection.Height);
  Result.Canvas.CopyRect(
    Rect(0, 0, FSelection.Width, FSelection.Height),
    FScreenBmp.Canvas, FSelection);
end;

procedure TOcrOverlayForm.WMEraseBkgnd(var Msg: TWMEraseBkgnd);
begin
  Msg.Result := 1;
end;

procedure TOcrOverlayForm.WMPaint(var Msg: TWMPaint);
var
  PS: TPaintStruct;
  DC: HDC;
  W, H: Integer;
begin
  if Msg.DC <> 0 then
  begin
    if Assigned(FBufferBmp) then
      BitBlt(Msg.DC, 0, 0, FDeskWidth, FDeskHeight,
        FBufferBmp.Canvas.Handle, 0, 0, SRCCOPY);
    Exit;
  end;

  DC := BeginPaint(Handle, PS);
  try
    if Assigned(FBufferBmp) then
    begin
      W := PS.rcPaint.Right - PS.rcPaint.Left;
      H := PS.rcPaint.Bottom - PS.rcPaint.Top;
      if (W > 0) and (H > 0) then
        BitBlt(DC, PS.rcPaint.Left, PS.rcPaint.Top, W, H,
          FBufferBmp.Canvas.Handle, PS.rcPaint.Left, PS.rcPaint.Top, SRCCOPY);
    end;
  finally
    EndPaint(Handle, PS);
  end;
end;

procedure TOcrOverlayForm.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;
  if Button = mbRight then
  begin
    ModalResult := mrCancel;
    Exit;
  end;
  if Button = mbLeft then
  begin
    FStartPt := Point(X, Y);
    FEndPt := FStartPt;
    FDragging := True;
    UpdateSelectionRegion(NormalizedSelection(FStartPt, FEndPt));
  end;
end;

procedure TOcrOverlayForm.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if FDragging then
  begin
    FEndPt := Point(X, Y);
    UpdateSelectionRegion(NormalizedSelection(FStartPt, FEndPt));
  end;
end;

procedure TOcrOverlayForm.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;
  if (Button = mbLeft) and FDragging then
  begin
    FDragging := False;
    FEndPt := Point(X, Y);
    FSelection := NormalizedSelection(FStartPt, FEndPt);
    if (FSelection.Width >= 8) and (FSelection.Height >= 8) then
      ModalResult := mrOk
    else
      ModalResult := mrCancel;
  end;
end;

procedure TOcrOverlayForm.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end;
end;

// Úprava výřezu pro herní fonty: zvětšení, stupně šedi, roztažení kontrastu,
// automatická inverze světlého textu na tmavém pozadí a bílý okraj
function PreprocessForOcr(ASrc: TBitmap): TBitmap;
const
  Pad = 16;
var
  Scale, W, H, X, Y, I, L, LowP, HighP, Range, Val: Integer;
  WorkBmp: TBitmap;
  Px: PRGBQuad;
  Hist: array[0..255] of Integer;
  SumLuma, TotalPx, LowTarget, HighTarget, Acc: Int64;
  LowFound, ShouldInvert: Boolean;
begin
  if (ASrc.Height < 35) and (ASrc.Width * 3 <= 2400) and (ASrc.Height * 3 <= 2400) then
    Scale := 3
  else if (ASrc.Height < 180) and (ASrc.Width * 2 <= 2400) and (ASrc.Height * 2 <= 2400) then
    Scale := 2
  else
    Scale := 1;

  W := ASrc.Width * Scale;
  H := ASrc.Height * Scale;

  WorkBmp := TBitmap.Create;
  try
    WorkBmp.PixelFormat := pf32bit;
    WorkBmp.SetSize(W, H);

    SetStretchBltMode(WorkBmp.Canvas.Handle, HALFTONE);
    SetBrushOrgEx(WorkBmp.Canvas.Handle, 0, 0, nil);
    StretchBlt(WorkBmp.Canvas.Handle, 0, 0, W, H,
      ASrc.Canvas.Handle, 0, 0, ASrc.Width, ASrc.Height, SRCCOPY);

    FillChar(Hist, SizeOf(Hist), 0);
    SumLuma := 0;

    for Y := 0 to H - 1 do
    begin
      Px := PRGBQuad(WorkBmp.ScanLine[Y]);
      for X := 0 to W - 1 do
      begin
        L := (Integer(Px.rgbRed) * 299 + Integer(Px.rgbGreen) * 587 +
              Integer(Px.rgbBlue) * 114) div 1000;
        L := EnsureRange(L, 0, 255);
        Px.rgbBlue := Byte(L);
        Px.rgbGreen := Byte(L);
        Px.rgbRed := Byte(L);
        Inc(Hist[L]);
        Inc(SumLuma, L);
        Inc(Px);
      end;
    end;

    TotalPx := Int64(W) * Int64(H);
    LowTarget := TotalPx div 50;          // 2 %
    HighTarget := (TotalPx * 49) div 50;  // 98 %
    Acc := 0;
    LowP := 0;
    HighP := 255;
    LowFound := False;

    for I := 0 to 255 do
    begin
      Inc(Acc, Hist[I]);
      if (not LowFound) and (Acc >= LowTarget) then
      begin
        LowP := I;
        LowFound := True;
      end;
      if Acc >= HighTarget then
      begin
        HighP := I;
        Break;
      end;
    end;

    ShouldInvert := (SumLuma div TotalPx) < 128;
    Range := HighP - LowP;

    for Y := 0 to H - 1 do
    begin
      Px := PRGBQuad(WorkBmp.ScanLine[Y]);
      for X := 0 to W - 1 do
      begin
        L := Px.rgbBlue;
        if Range >= 20 then
          Val := EnsureRange(MulDiv(L - LowP, 255, Range), 0, 255)
        else
          Val := L;

        if ShouldInvert then
          Val := 255 - Val;

        Px.rgbBlue := Byte(Val);
        Px.rgbGreen := Byte(Val);
        Px.rgbRed := Byte(Val);
        Px.rgbReserved := 255;
        Inc(Px);
      end;
    end;

    // Uložení do pf24bit na bílém pozadí -> PNG bez problémů s průhledností
    Result := TBitmap.Create;
    try
      Result.PixelFormat := pf24bit;
      Result.SetSize(W + Pad * 2, H + Pad * 2);
      Result.Canvas.Brush.Color := clWhite;
      Result.Canvas.FillRect(Rect(0, 0, Result.Width, Result.Height));
      BitBlt(Result.Canvas.Handle, Pad, Pad, W, H,
        WorkBmp.Canvas.Handle, 0, 0, SRCCOPY);
    except
      Result.Free;
      raise;
    end;
  finally
    WorkBmp.Free;
  end;
end;

function CleanOcrText(const S: string): string;
var
  I, OutLen: Integer;
  Ch: Char;
  LastSpace: Boolean;
begin
  SetLength(Result, Length(S));
  OutLen := 0;
  LastSpace := True;

  for I := 1 to Length(S) do
  begin
    Ch := S[I];
    if (Ch <= ' ') or (Ch = #160) then
    begin
      if not LastSpace then
      begin
        Inc(OutLen);
        Result[OutLen] := ' ';
        LastSpace := True;
      end;
    end
    else
    begin
      Inc(OutLen);
      Result[OutLen] := Ch;
      LastSpace := False;
    end;
  end;

  if (OutLen > 0) and (Result[OutLen] = ' ') then
    Dec(OutLen);

  SetLength(Result, OutLen);
end;

function BuildOcrPowerShellScript: string;
begin
  Result :=
    'param([string]$ImagePath, [string]$OutPath)' + sLineBreak +
    '$ErrorActionPreference = ''Stop''' + sLineBreak +
    '$utf8 = New-Object System.Text.UTF8Encoding($false)' + sLineBreak +
    'try {' + sLineBreak +
    '  Add-Type -AssemblyName System.Runtime.WindowsRuntime' + sLineBreak +
    '  $null = [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]' + sLineBreak +
    '  $null = [Windows.Storage.FileAccessMode, Windows.Storage, ContentType = WindowsRuntime]' + sLineBreak +
    '  $null = [Windows.Storage.Streams.IRandomAccessStream, Windows.Storage.Streams, ContentType = WindowsRuntime]' + sLineBreak +
    '  $null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType = WindowsRuntime]' + sLineBreak +
    '  $null = [Windows.Graphics.Imaging.SoftwareBitmap, Windows.Graphics.Imaging, ContentType = WindowsRuntime]' + sLineBreak +
    '  $null = [Windows.Graphics.Imaging.BitmapPixelFormat, Windows.Graphics.Imaging, ContentType = WindowsRuntime]' + sLineBreak +
    '  $null = [Windows.Graphics.Imaging.BitmapAlphaMode, Windows.Graphics.Imaging, ContentType = WindowsRuntime]' + sLineBreak +
    '  $null = [Windows.Globalization.Language, Windows.Globalization, ContentType = WindowsRuntime]' + sLineBreak +
    '  $null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]' + sLineBreak +
    '  $null = [Windows.Media.Ocr.OcrResult, Windows.Foundation, ContentType = WindowsRuntime]' + sLineBreak +
    '  $asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {' + sLineBreak +
    '    $_.Name -eq ''AsTask'' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq ''IAsyncOperation`1''' + sLineBreak +
    '  })[0]' + sLineBreak +
    '  function Await($WinRtTask, $ResultType) {' + sLineBreak +
    '    $asTask = $asTaskGeneric.MakeGenericMethod($ResultType)' + sLineBreak +
    '    $netTask = $asTask.Invoke($null, @($WinRtTask))' + sLineBreak +
    '    $netTask.Wait(-1) | Out-Null' + sLineBreak +
    '    return $netTask.Result' + sLineBreak +
    '  }' + sLineBreak +
    '  $file = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($ImagePath)) ([Windows.Storage.StorageFile])' + sLineBreak +
    '  $stream = Await ($file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])' + sLineBreak +
    '  $bitmap = $null' + sLineBreak +
    '  try {' + sLineBreak +
    '    $decoder = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])' + sLineBreak +
    '    $bitmap = Await ($decoder.GetSoftwareBitmapAsync([Windows.Graphics.Imaging.BitmapPixelFormat]::Bgra8, [Windows.Graphics.Imaging.BitmapAlphaMode]::Premultiplied)) ([Windows.Graphics.Imaging.SoftwareBitmap])' + sLineBreak +
    '  } finally {' + sLineBreak +
    '    $stream.Dispose()' + sLineBreak +
    '  }' + sLineBreak +
    '  try {' + sLineBreak +
    '    $engine = $null' + sLineBreak +
    '    $csLang = [Windows.Globalization.Language]::new(''cs-CZ'')' + sLineBreak +
    '    if ([Windows.Media.Ocr.OcrEngine]::IsLanguageSupported($csLang)) {' + sLineBreak +
    '      $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($csLang)' + sLineBreak +
    '    }' + sLineBreak +
    '    if ($null -eq $engine) {' + sLineBreak +
    '      $csShort = [Windows.Globalization.Language]::new(''cs'')' + sLineBreak +
    '      if ([Windows.Media.Ocr.OcrEngine]::IsLanguageSupported($csShort)) {' + sLineBreak +
    '        $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($csShort)' + sLineBreak +
    '      }' + sLineBreak +
    '    }' + sLineBreak +
    '    if ($null -eq $engine) {' + sLineBreak +
    '      $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()' + sLineBreak +
    '    }' + sLineBreak +
    '    if ($null -eq $engine) {' + sLineBreak +
    '      throw ''V systému není dostupný žádný jazykový balíček pro Windows OCR.''' + sLineBreak +
    '    }' + sLineBreak +
    '    $result = Await ($engine.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult])' + sLineBreak +
    '    $usedLang = $engine.RecognizerLanguage.LanguageTag' + sLineBreak +
    '    $text = ($result.Lines | ForEach-Object { $_.Text }) -join '' ''' + sLineBreak +
    '    [System.IO.File]::WriteAllText($OutPath, (''OK:'' + $usedLang + [Environment]::NewLine + $text), $utf8)' + sLineBreak +
    '  } finally {' + sLineBreak +
    '    if ($null -ne $bitmap) { $bitmap.Dispose() }' + sLineBreak +
    '  }' + sLineBreak +
    '} catch {' + sLineBreak +
    '  [System.IO.File]::WriteAllText($OutPath, (''ERR:'' + $_.Exception.Message), $utf8)' + sLineBreak +
    '  exit 1' + sLineBreak +
    '}' + sLineBreak;
end;

procedure SafeDeleteFile(const AFile: string);
begin
  if (AFile <> '') and TFile.Exists(AFile) then
  begin
    try
      TFile.Delete(AFile);
    except
    end;
  end;
end;

// Samostatná procedura neuchovává Self -> bezpečná i při zavření okna během OCR
procedure RunOcrAsync(const APngPath: string);
begin
  TTask.Run(
    procedure
    var
      TempDir, BaseName, ScriptPath, OutPath, PsExe, CmdLine, RawOut, FirstLine: string;
      OcrText, LangTag, ErrMsg: string;
      SI: TStartupInfo;
      PI: TProcessInformation;
      WaitRes: DWORD;
      Ok: Boolean;
      BreakPos: Integer;
    begin
      Ok := False;
      OcrText := '';
      LangTag := '';
      ErrMsg := '';
      ScriptPath := '';
      OutPath := '';
      try
        TempDir := TPath.GetTempPath;
        BaseName := 'triton_ocr_' + TPath.GetRandomFileName;
        ScriptPath := TPath.Combine(TempDir, BaseName + '.ps1');
        OutPath := TPath.Combine(TempDir, BaseName + '.txt');

        // TEncoding.UTF8 v Delphi zapíše UTF-8 s BOM, což Windows PowerShell 5.1 čte bez problémů
        TFile.WriteAllText(ScriptPath, BuildOcrPowerShellScript, TEncoding.UTF8);

        PsExe := TPath.Combine(GetEnvironmentVariable('SystemRoot'),
          'System32\WindowsPowerShell\v1.0\powershell.exe');
        if not TFile.Exists(PsExe) then
          PsExe := 'powershell.exe';

        CmdLine := Format(
          '"%s" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%s" -ImagePath "%s" -OutPath "%s"',
          [PsExe, ScriptPath, APngPath, OutPath]);
        UniqueString(CmdLine);

        FillChar(SI, SizeOf(SI), 0);
        SI.cb := SizeOf(SI);
        SI.dwFlags := STARTF_USESHOWWINDOW;
        SI.wShowWindow := SW_HIDE;
        FillChar(PI, SizeOf(PI), 0);

        if not CreateProcessW(nil, PChar(CmdLine), nil, nil, False,
          CREATE_NO_WINDOW, nil, nil, SI, PI) then
          ErrMsg := 'Nelze spustit Windows PowerShell (' + SysErrorMessage(GetLastError) + ').'
        else
        begin
          try
            WaitRes := WaitForSingleObject(PI.hProcess, 25000);
            if WaitRes = WAIT_TIMEOUT then
            begin
              TerminateProcess(PI.hProcess, 1);
              ErrMsg := 'Vypršel časový limit pro OCR.';
            end
            else if TFile.Exists(OutPath) then
            begin
              RawOut := TFile.ReadAllText(OutPath, TEncoding.UTF8);
              BreakPos := Pos(#10, RawOut);
              if BreakPos > 0 then
              begin
                FirstLine := Trim(Copy(RawOut, 1, BreakPos - 1));
                OcrText := Copy(RawOut, BreakPos + 1, MaxInt);
              end
              else
              begin
                FirstLine := Trim(RawOut);
                OcrText := '';
              end;

              if FirstLine.StartsWith('OK:') then
              begin
                LangTag := Copy(FirstLine, 4, MaxInt);
                Ok := True;
              end
              else if RawOut.StartsWith('ERR:') then
                ErrMsg := Trim(Copy(RawOut, 5, MaxInt))
              else
                ErrMsg := 'Neočekávaný výstup z OCR.';
            end
            else
              ErrMsg := 'OCR nevytvořilo žádný výstup.';
          finally
            CloseHandle(PI.hThread);
            CloseHandle(PI.hProcess);
          end;
        end;
      except
        on E: Exception do
          ErrMsg := E.Message;
      end;

      SafeDeleteFile(APngPath);
      SafeDeleteFile(ScriptPath);
      SafeDeleteFile(OutPath);

      TThread.Queue(nil,
        procedure
        begin
          if Assigned(OsvForm) and (not (csDestroying in OsvForm.ComponentState)) then
            OsvForm.HandleOcrResult(Ok, OcrText, LangTag, ErrMsg);
        end);
    end);
end;

procedure TOsvForm.btnScanClick(Sender: TObject);
var
  SavedVisible: Boolean;
  Overlay: TOcrOverlayForm;
  RawCrop, ProcBmp: TBitmap;
  Png: TPngImage;
  TempPng: string;
begin
  if FOcrRunning then
    Exit;

  SavedVisible := Visible;
  if SavedVisible then
  begin
    Hide;
    // Krátká pauza, aby Windows stihlo skrýt okno před sejmutím obrazovky
    Sleep(220);
  end;

  RawCrop := nil;
  Overlay := TOcrOverlayForm.CreateNew(nil);
  try
    Overlay.CaptureDesktop;
    if Overlay.ShowModal = mrOk then
      RawCrop := Overlay.BuildCroppedBitmap;
  finally
    Overlay.Free;
  end;

  if SavedVisible then
  begin
    Show;
    if FStayOnTop then
      SetWindowPos(Handle, HWND_TOPMOST, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE)
    else
      BringToFront;
  end;

  if not Assigned(RawCrop) then
    Exit;

  TempPng := '';
try
    try
      ProcBmp := PreprocessForOcr(RawCrop);
      try
        Png := TPngImage.Create;
        try
          Png.Assign(ProcBmp);
          TempPng := TPath.Combine(TPath.GetTempPath,
            'triton_ocr_' + TPath.GetRandomFileName + '.png');
          Png.SaveToFile(TempPng);
        finally
          Png.Free;
        end;
      finally
        ProcBmp.Free;
      end;
    except
      on E: Exception do
      begin
        SafeDeleteFile(TempPng);
        lblInfo.Caption := 'Chyba při přípravě obrázku: ' + E.Message;
        Exit;
      end;
    end;
  finally
    RawCrop.Free;
  end;

  FOcrRunning := True;
  btnScan.Enabled := False;
  lblInfo.Caption := 'Rozpoznávám text (Windows OCR)...';
  RunOcrAsync(TempPng);
end;

procedure TOsvForm.HandleOcrResult(ASuccess: Boolean;
  const AOcrText, ALang, AErrMsg: string);
var
  Cleaned, Preview, LangNote: string;
  RawQ, NormQ: string;
  QRawTokens, QNormTokens: TArray<string>;
  I, BestIdx: Integer;
  Score, BestScore: Double;
begin
  FOcrRunning := False;
  btnScan.Enabled := True;

  if not ASuccess then
  begin
    lblInfo.Caption := 'OCR chyba: ' + AErrMsg;
    Exit;
  end;

  Cleaned := CleanOcrText(AOcrText);
  if Cleaned = '' then
  begin
    lblInfo.Caption := 'Na vybraném místě nebyl rozpoznán žádný text.';
    Exit;
  end;

  // Předběžné vyhledání proti osvicenstvi.json
  RawQ := NormalizeText(Cleaned, True);
  NormQ := NormalizeText(Cleaned, False);
  QRawTokens := RawQ.Split([' '], TStringSplitOptions.ExcludeEmpty);
  QNormTokens := NormQ.Split([' '], TStringSplitOptions.ExcludeEmpty);

  BestIdx := -1;
  BestScore := 0.0;
  for I := 0 to High(FEntries) do
  begin
    Score := ScoreEntry(FEntries[I], RawQ, NormQ, QRawTokens, QNormTokens);
    if Score > BestScore then
    begin
      BestScore := Score;
      BestIdx := I;
    end;
  end;

  // Pokud jsme našli spolehlivou shodu v JSONu, vložíme do SearchBoxu rovnou ji (bez balastu)
  if (BestIdx <> -1) and (BestScore >= 6000.0) then
    sbSearch.Text := FEntries[BestIdx].SourceText
  else
    sbSearch.Text := Cleaned;

  tmrDebounce.Enabled := False;
  UpdateResult;

  if Length(Cleaned) > 42 then
    Preview := Copy(Cleaned, 1, 42) + '...'
  else
    Preview := Cleaned;

  if ALang.ToLower.StartsWith('cs') then
    LangNote := ''
  else
    LangNote := Format(' [%s]', [ALang]);

  lblInfo.Caption := Format('%s (OCR%s: "%s")',
    [lblInfo.Caption, LangNote, Preview]);
end;

procedure TOsvForm.btnOpenGitHubClick(Sender: TObject);
begin
  ShellExecute(Handle, 'open', PChar(JSON_VIEW_URL), nil, nil, SW_SHOWNORMAL);
end;

procedure TOsvForm.btnClearSearchClick(Sender: TObject);
begin
  sbSearch.Text := '';
  tmrDebounce.Enabled := False;
  UpdateResult;
  sbSearch.SetFocus;
end;

end.
