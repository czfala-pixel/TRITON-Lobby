unit tRuny;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TfRuny = class(TForm)
    lblNadpis: TLabel;
    // Helma
    gbHelma: TGroupBox;
    lblHelmaSlot1: TLabel;
    lblHelmaSlot2: TLabel;
    lblHelmaSlot3: TLabel;
    cbHelmaEl1: TComboBox;
    cbHelmaRuna1: TComboBox;
    cbHelmaEl2: TComboBox;
    cbHelmaRuna2: TComboBox;
    cbHelmaEl3: TComboBox;
    cbHelmaRuna3: TComboBox;
    // Štít
    gbStit: TGroupBox;
    lblStitSlot1: TLabel;
    lblStitSlot2: TLabel;
    lblStitSlot3: TLabel;
    cbStitEl1: TComboBox;
    cbStitRuna1: TComboBox;
    cbStitEl2: TComboBox;
    cbStitRuna2: TComboBox;
    cbStitEl3: TComboBox;
    cbStitRuna3: TComboBox;
    // Boty
    gbBoty: TGroupBox;
    lblBotySlot1: TLabel;
    lblBotySlot2: TLabel;
    lblBotySlot3: TLabel;
    cbBotyEl1: TComboBox;
    cbBotyRuna1: TComboBox;
    cbBotyEl2: TComboBox;
    cbBotyRuna2: TComboBox;
    cbBotyEl3: TComboBox;
    cbBotyRuna3: TComboBox;
    // Bonusové odolnosti (Rozvoj, Biolog, Alcha)
    gbBonusy: TGroupBox;
    chkRozvoj: TCheckBox;
    chkBiolog: TCheckBox;
    chkAlcha: TCheckBox;
    // Výsledky a tlačítka
    pnlVysledek: TPanel;
    lblVysledekTemnota: TLabel;
    lblVysledekZeme: TLabel;
    lblVysledekLed: TLabel;
    btnReset: TButton;
    btnZavrit: TButton;
    procedure FormCreate(Sender: TObject);
    procedure RunaChange(Sender: TObject);
    procedure btnResetClick(Sender: TObject);
    procedure btnZavritClick(Sender: TObject);
  private
    FElementCombos: array[0..8] of TComboBox;
    FRunaCombos: array[0..8] of TComboBox;
    procedure NaplnElementy(ACombo: TComboBox);
    procedure NaplnRuny(ACombo: TComboBox);
    function HodnotaRuny(AIndex: Integer): Integer;
    procedure PrepocitejOdolnosti;
  public
    { Public declarations }
  end;

var
  fRuny: TfRuny;

implementation

{$R *.dfm}

procedure TfRuny.NaplnElementy(ACombo: TComboBox);
begin
  ACombo.Items.BeginUpdate;
  try
    ACombo.Items.Clear;
    ACombo.Items.Add('Žádný');
    ACombo.Items.Add('Temnota');
    ACombo.Items.Add('Země');
    ACombo.Items.Add('Led');
    ACombo.ItemIndex := 0;
  finally
    ACombo.Items.EndUpdate;
  end;
end;

procedure TfRuny.NaplnRuny(ACombo: TComboBox);
begin
  ACombo.Items.BeginUpdate;
  try
    ACombo.Items.Clear;
    ACombo.Items.Add('Žádná (0 %)');
    ACombo.Items.Add('Runa I (6 %)');
    ACombo.Items.Add('Runa II (8 %)');
    ACombo.Items.Add('Runa III (10 %)');
    ACombo.ItemIndex := 0;
  finally
    ACombo.Items.EndUpdate;
  end;
end;

function TfRuny.HodnotaRuny(AIndex: Integer): Integer;
begin
  case AIndex of
    1: Result := 6;   // Runa I
    2: Result := 8;   // Runa II
    3: Result := 10;  // Runa III
  else
    Result := 0;      // Žádná
  end;
end;

procedure TfRuny.FormCreate(Sender: TObject);
var
  I: Integer;
begin
  // Helma (sloty 0..2)
  FElementCombos[0] := cbHelmaEl1;  FRunaCombos[0] := cbHelmaRuna1;
  FElementCombos[1] := cbHelmaEl2;  FRunaCombos[1] := cbHelmaRuna2;
  FElementCombos[2] := cbHelmaEl3;  FRunaCombos[2] := cbHelmaRuna3;

  // Štít (sloty 3..5)
  FElementCombos[3] := cbStitEl1;   FRunaCombos[3] := cbStitRuna1;
  FElementCombos[4] := cbStitEl2;   FRunaCombos[4] := cbStitRuna2;
  FElementCombos[5] := cbStitEl3;   FRunaCombos[5] := cbStitRuna3;

  // Boty (sloty 6..8)
  FElementCombos[6] := cbBotyEl1;   FRunaCombos[6] := cbBotyRuna1;
  FElementCombos[7] := cbBotyEl2;   FRunaCombos[7] := cbBotyRuna2;
  FElementCombos[8] := cbBotyEl3;   FRunaCombos[8] := cbBotyRuna3;

  for I := 0 to 8 do
  begin
    NaplnElementy(FElementCombos[I]);
    NaplnRuny(FRunaCombos[I]);
  end;

  PrepocitejOdolnosti;
end;

procedure TfRuny.PrepocitejOdolnosti;
var
  I, Hodnota, ZakladBonus: Integer;
  CelkemTemnota, CelkemZeme, CelkemLed: Integer;
begin
  // Základní bonusy pro všechny elementy
  ZakladBonus := 0;
  if chkRozvoj.Checked then
    Inc(ZakladBonus, 20);
  if chkBiolog.Checked then
    Inc(ZakladBonus, 15);
  if chkAlcha.Checked then
    Inc(ZakladBonus, 27);

  CelkemTemnota := ZakladBonus;
  CelkemZeme    := ZakladBonus;
  CelkemLed     := ZakladBonus;

  for I := 0 to 8 do
  begin
    FRunaCombos[I].Enabled := FElementCombos[I].ItemIndex > 0;
    if not FRunaCombos[I].Enabled then
      Continue;

    Hodnota := HodnotaRuny(FRunaCombos[I].ItemIndex);
    case FElementCombos[I].ItemIndex of
      1: Inc(CelkemTemnota, Hodnota); // Temnota
      2: Inc(CelkemZeme, Hodnota);    // Země
      3: Inc(CelkemLed, Hodnota);     // Led
    end;
  end;

  lblVysledekTemnota.Caption := Format('Odolnost temnota' + sLineBreak + '%d %%', [CelkemTemnota]);
  lblVysledekZeme.Caption    := Format('Odolnost země' + sLineBreak + '%d %%', [CelkemZeme]);
  lblVysledekLed.Caption     := Format('Odolnost led' + sLineBreak + '%d %%', [CelkemLed]);
end;

procedure TfRuny.RunaChange(Sender: TObject);
begin
  PrepocitejOdolnosti;
end;

procedure TfRuny.btnResetClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to 8 do
  begin
    FElementCombos[I].ItemIndex := 0;
    FRunaCombos[I].ItemIndex := 0;
  end;

  chkRozvoj.Checked := False;
  chkBiolog.Checked := False;
  chkAlcha.Checked := False;

  PrepocitejOdolnosti;
end;

procedure TfRuny.btnZavritClick(Sender: TObject);
begin
  Close;
end;

end.
