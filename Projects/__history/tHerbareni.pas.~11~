unit tHerbareni;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons, Vcl.ComCtrls, Vcl.Menus, System.UITypes ;

type
  TSecondaryForm = class(TForm)
    btnZelena: TButton;
    chkZelena: TCheckBox;
    lblZelena: TLabel;

    btnModra: TButton;
    chkModra: TCheckBox;
    lblModra: TLabel;

    btnCervena: TButton;
    chkCervena: TCheckBox;
    lblCervena: TLabel;

    btnFialova: TButton;
    chkFialova: TCheckBox;
    lblFialova: TLabel;

    btnTemna: TButton;
    chkTemna: TCheckBox;
    lblTemna: TLabel;

    Timer1: TTimer;
    Label1: TLabel;
    StatusBar1: TStatusBar;

    procedure FormCreate(Sender: TObject);
    procedure btnZelenaClick(Sender: TObject);
    procedure btnModraClick(Sender: TObject);
    procedure btnCervenaClick(Sender: TObject);
    procedure btnFialovaClick(Sender: TObject);
    procedure btnTemnaClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);

    private
    SekundZelena: Integer;
    SekundModra: Integer;
    SekundCervena: Integer;
    SekundFialova: Integer;
    SekundTemna: Integer;
    procedure UpozorniBylinu(const Zprava: string);
    function FormatujCas(Sekund: Integer): string;
  public
    { Public declarations }
  end;

var
  SecondaryForm: TSecondaryForm;

implementation

{$R *.dfm}

function TSecondaryForm.FormatujCas(Sekund: Integer): string;
var
  Hodin, Minuty, Sekundy: Integer;
begin
  if Sekund <= 0 then
    Result := '00:00'
  else
  begin
    Hodin := Sekund div 3600;
    Minuty := (Sekund mod 3600) div 60;
    Sekundy := Sekund mod 60;

    if Hodin > 0 then
      Result := Format('%d:%.2d:%.2d', [Hodin, Minuty, Sekundy])
    else
      Result := Format('%.2d:%.2d', [Minuty, Sekundy]);
  end;
end;


procedure TSecondaryForm.FormCreate(Sender: TObject);
begin
  btnZelena.Caption := 'Zelena';
  btnModra.Caption := 'Modra';
  btnCervena.Caption := 'Cervena';
  btnFialova.Caption := 'Fialova';
  btnTemna.Caption := 'Temna';

  chkZelena.Caption := 'Speciální èas';
  chkModra.Caption := 'Speciální èas';
  chkCervena.Caption := 'Speciální èas';
  chkFialova.Caption := 'Speciální èas';
  chkTemna.Caption := 'Speciální èas';

  SekundZelena := 0;
  SekundModra := 0;
  SekundCervena := 0;
  SekundFialova := 0;
  SekundTemna := 0;

  lblZelena.Caption := 'Neaktivní';
  lblModra.Caption := 'Neaktivní';
  lblCervena.Caption := 'Neaktivní';
  lblFialova.Caption := 'Neaktivní';
  lblTemna.Caption := 'Neaktivní';

  Timer1.Interval := 1000;
  Timer1.Enabled := True;
end;


// --- TLAÈÍTKA S PØEVODEM HODIN NA SEKUNDY ---

procedure TSecondaryForm.btnZelenaClick(Sender: TObject);
begin
  if chkZelena.Checked then
    SekundZelena := (3 * 3600) + (5 * 60)   // 3h 05m = 11100 s
  else
    SekundZelena := (4 * 3600) + (15 * 60);  // 4h 15m = 15300 s
  lblZelena.Caption := FormatujCas(SekundZelena);
end;

procedure TSecondaryForm.btnModraClick(Sender: TObject);
begin
  if chkModra.Checked then
    SekundModra := (4 * 3600) + (5 * 60)    // 4h 05m = 14700 s
  else
    SekundModra := (5 * 3600) + (35 * 60);   // 5h 35m = 20100 s
  lblModra.Caption := FormatujCas(SekundModra);
end;

procedure TSecondaryForm.btnCervenaClick(Sender: TObject);
begin
  if chkCervena.Checked then
    SekundCervena := (5 * 3600) + (2 * 60)   // 5h 02m = 18120 s
  else
    SekundCervena := (6 * 3600) + (55 * 60);  // 6h 55m = 24900 s
  lblCervena.Caption := FormatujCas(SekundCervena);
end;

procedure TSecondaryForm.btnFialovaClick(Sender: TObject);
begin
  if chkFialova.Checked then
    SekundFialova := (6 * 3600) + (1 * 60)   // 6h 01m = 21660 s
  else
    SekundFialova := (8 * 3600) + (15 * 60);  // 8h 15m = 29700 s
  lblFialova.Caption := FormatujCas(SekundFialova);
end;

procedure TSecondaryForm.btnTemnaClick(Sender: TObject);
begin
  if chkTemna.Checked then
    SekundTemna := (6 * 3600) + (59 * 60)  // 6h 59m = 25140 s
  else
    SekundTemna := (9 * 3600) + (35 * 60); // 9h 35m = 34500 s
  lblTemna.Caption := FormatujCas(SekundTemna);
end;

// --- HLAVNÍ ÈASOVAÈ ---

procedure TSecondaryForm.Timer1Timer(Sender: TObject);
begin
  if SekundZelena > 0 then
  begin
    Dec(SekundZelena);
    lblZelena.Caption := FormatujCas(SekundZelena);
    if SekundZelena = 0 then
    begin
      lblZelena.Caption := 'Vypìstováno!';
      UpozorniBylinu('Èas sklidit zelenou bylinu!');
    end;
  end;

  if SekundModra > 0 then
  begin
    Dec(SekundModra);
    lblModra.Caption := FormatujCas(SekundModra);
    if SekundModra = 0 then
    begin
      lblModra.Caption := 'Vypìstováno!';
      UpozorniBylinu('Èas sklidit modrou bylinu!');
    end;
  end;

  if SekundCervena > 0 then
  begin
    Dec(SekundCervena);
    lblCervena.Caption := FormatujCas(SekundCervena);
    if SekundCervena = 0 then
    begin
      lblCervena.Caption := 'Vypìstováno!';
      UpozorniBylinu('Èas sklidit èervenou bylinu!');
    end;
  end;

  if SekundFialova > 0 then
  begin
    Dec(SekundFialova);
    lblFialova.Caption := FormatujCas(SekundFialova);
    if SekundFialova = 0 then
    begin
      lblFialova.Caption := 'Vypìstováno!';
      UpozorniBylinu('Èas sklidit fialovou bylinu!');
    end;
  end;

  if SekundTemna > 0 then
  begin
    Dec(SekundTemna);
    lblTemna.Caption := FormatujCas(SekundTemna);
    if SekundTemna = 0 then
    begin
      lblTemna.Caption := 'Vypìstováno!';
      UpozorniBylinu('Èas sklidit temnou bylinu!');
    end;
  end;
end;

procedure TSecondaryForm.UpozorniBylinu(const Zprava: string);
begin
  // Pøehraje systémový zvuk upozornìní okamžitì
  MessageBeep(MB_ICONINFORMATION);

  // Zobrazí dialogové okno navrchu (MB_TOPMOST) v samostatném vláknì,
  // aby nezastavilo odpoèet ostatních bylin na pozadí
  TThread.CreateAnonymousThread(
    procedure
    begin
      MessageBox(0, PChar(Zprava), 'Herbaøení - Hotovo',
        MB_OK or MB_ICONINFORMATION or MB_TOPMOST or MB_SETFOREGROUND);
    end
  ).Start;
end;

end.
