unit tBonusy;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ComCtrls;

type
  TfrmBonusy = class(TForm)
    lblNadpis: TLabel;
    lblLevel: TLabel;
    lblZamereni: TLabel;
    lblPopis: TLabel;
    lblPoznamka: TLabel;
    cmbLevel: TComboBox;
    cmbZamereni: TComboBox;
    lvDoporuceni: TListView;
    procedure FormCreate(Sender: TObject);
    procedure FiltrChange(Sender: TObject);
  private
    procedure ZobrazDoporuceni;
    function PopisLevelu(Index: Integer): string;
  public
  end;

var
  frmBonusy: TfrmBonusy;

implementation

{$R *.dfm}

procedure TfrmBonusy.FormCreate(Sender: TObject);
begin
  cmbLevel.Items.Add('1–30');
  cmbLevel.Items.Add('31–55');
  cmbLevel.Items.Add('56–75');
  cmbLevel.Items.Add('76–90');
  cmbLevel.Items.Add('91–105');
  cmbLevel.Items.Add('106+');
  cmbZamereni.Items.Add('PvM');
  cmbZamereni.Items.Add('PvP');
  cmbLevel.ItemIndex := 0;
  cmbZamereni.ItemIndex := 0;
  ZobrazDoporuceni;
end;

function TfrmBonusy.PopisLevelu(Index: Integer): string;
begin
  case Index of
    0: Result := 'Zaèátek: staèí levné a použitelné bonusy; nevyplatí se spotøebovat mnoho zmìn na pøechodné výbavì.';
    1: Result := 'Nižší levely: drž se univerzálních bonusù a výbavu zbyteènì nepøetáèej, pokud ji brzy vymìníš.';
    2: Result := 'Støední levely: zaèni skládat stabilní výbavu podle toho, zda pøevážnì farmíš, nebo hraješ proti hráèùm.';
    3: Result := 'Vyšší levely: pøizpùsob bonusy konkrétní oblasti, typu monster a obsahu, který právì hraješ.';
    4: Result := 'Endgame pøíprava: vyvaž poškození, HP a odolnosti podle cílového dungeonu èi protivníka.';
  else
    Result := 'Endgame: dolaïuj sestavu na konkrétní monstra nebo PvP soupeøe a usiluj o vysoké hodnoty bonusù.';
  end;
end;

procedure TfrmBonusy.FiltrChange(Sender: TObject);
begin
  ZobrazDoporuceni;
end;

procedure TfrmBonusy.ZobrazDoporuceni;
var
  Polozka: TListItem;
  PvP: Boolean;
  LevelIndex: Integer;
  procedure Pridej(const Slot, Prvni, Druhy, Treti, Poznamka: string);
  begin
    Polozka := lvDoporuceni.Items.Add;
    Polozka.Caption := Slot;
    Polozka.SubItems.Add(Prvni);
    Polozka.SubItems.Add(Druhy);
    Polozka.SubItems.Add(Treti);
    Polozka.SubItems.Add(Poznamka);
  end;
begin
  if (cmbLevel.ItemIndex < 0) or (cmbZamereni.ItemIndex < 0) then
    Exit;
  LevelIndex := cmbLevel.ItemIndex;
  PvP := cmbZamereni.ItemIndex = 1;
  lblPopis.Caption := PopisLevelu(LevelIndex);
  lvDoporuceni.Items.BeginUpdate;
  try
    lvDoporuceni.Items.Clear;
    if not PvP then
    begin
      Pridej('Zbraò', 'Prùmìrná škoda', 'Silný proti pøíšerám', 'Kritický zásah', 'Na farmení a bìžné PvM');
      Pridej('Brnìní', 'Max. HP', 'Odolnost dle obsahu', 'Obrana / regenerace', 'Pøežití má pøednost pøed drobným dmg');
      Pridej('Helma', 'Silný proti pøíšerám', 'Rychlost útoku', 'Otrava / HP', 'Uprav podle bosse a oblasti');
      Pridej('Štít', 'Blokování útokù', 'Silný proti pøíšerám', 'Odolnost proti omráèení', 'Zvol podle potøebné obrany');
      Pridej('Náhrdelník', 'Max. HP', 'Kritický zásah', 'Prùnikový zásah', 'Univerzální PvM volba');
      Pridej('Náramek', 'Silný proti pøíšerám', 'Max. HP', 'Magická odolnost', 'Pro bossy pøípadnì více odolnosti');
      Pridej('Náušnice', 'Silný proti pøíšerám', 'Odolnost dle oblasti', 'Síla / HP', 'Záleží na dostupných bonusech serveru');
      Pridej('Boty', 'Max. HP', 'Kritický zásah', 'Odolnost proti šípùm', 'Pro dungeony uprav podle nepøátel');
    end
    else
    begin
      Pridej('Zbraò', 'Silný proti pololidem', 'Prùmìrná / schopnostní škoda', 'Kritický / prùnikový zásah', 'Záleží na typu zbranì a buildu');
      Pridej('Brnìní', 'Max. HP', 'Odolnost proti pololidem', 'Magická odolnost', 'Základ pro pøežití v soubojích');
      Pridej('Helma', 'Odolnost proti pololidem', 'Magická odolnost', 'Rychlost útoku / otrava', 'Podle protivníkù a povolání');
      Pridej('Štít', 'Odolnost proti pololidem', 'Blokování útokù', 'Odolnost proti omráèení', 'Kombinuj odolnosti podle soupeøù');
      Pridej('Náhrdelník', 'Max. HP', 'Odolnost proti pololidem', 'Kritický / prùnikový zásah', 'Útoèné èi obranné zamìøení');
      Pridej('Náramek', 'Odolnost proti pololidem', 'Magická odolnost', 'Max. HP', 'Proti magii preferuj magickou odolnost');
      Pridej('Náušnice', 'Odolnost proti pololidem', 'Odolnost proti šípùm', 'Síla / HP', 'Dolaï podle nejèastìjších soupeøù');
      Pridej('Boty', 'Max. HP', 'Odolnost proti pololidem', 'Kritický / prùnikový zásah', 'Pohyb a pøežití v PvP');
    end;
  finally
    lvDoporuceni.Items.EndUpdate;
  end;
  if LevelIndex <= 1 then
    lblPoznamka.Caption := 'Tip: Na tomto levelu používej pøehled jako základ, ale výbavu nepøetáèej draze. Konkrétní názvy a dostupnost bonusù ovìø ve høe.'
  else if LevelIndex >= 4 then
    lblPoznamka.Caption := 'Endgame: bonusy proti konkrétní rase monster nebo konkrétní odolnosti èasto pøeváží nad univerzální sestavou. Ovìø limity serveru.'
  else
    lblPoznamka.Caption := 'Poøadí je orientaèní. Dostupné bonusy, jejich síla i nejlepší kombinace se mohou lišit podle nastavení TRITON serveru.';
end;

end.

