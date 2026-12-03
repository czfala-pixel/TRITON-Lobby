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
    0: Result := 'Začátek: stačí levné a použitelné bonusy; nevyplatí se spotřebovat mnoho změn na přechodné výbavě.';
    1: Result := 'Nižší levely: drž se univerzálních bonusů a výbavu zbytečně nepřetáčej, pokud ji brzy vyměníš.';
    2: Result := 'Střední levely: začni skládat stabilní výbavu podle toho, zda převážně farmíš, nebo hraješ proti hráčům.';
    3: Result := 'Vyšší levely: přizpůsob bonusy konkrétní oblasti, typu monster a obsahu, který právě hraješ.';
    4: Result := 'Endgame příprava: vyvaž poškození, HP a odolnosti podle cílového dungeonu či protivníka.';
  else
    Result := 'Endgame: dolaďuj sestavu na konkrétní monstra nebo PvP soupeře a usiluj o vysoké hodnoty bonusů.';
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
      Pridej('Zbraň', 'Průměrná škoda', 'Silný proti příšerám', 'Kritický zásah', 'Na farmení a běžné PvM');
      Pridej('Brnění', 'Max. HP', 'Odolnost dle obsahu', 'Obrana / regenerace', 'Přežití má přednost před drobným dmg');
      Pridej('Helma', 'Silný proti příšerám', 'Rychlost útoku', 'Otrava / HP', 'Uprav podle bosse a oblasti');
      Pridej('Štít', 'Blokování útoků', 'Silný proti příšerám', 'Odolnost proti omráčení', 'Zvol podle potřebné obrany');
      Pridej('Náhrdelník', 'Max. HP', 'Kritický zásah', 'Průnikový zásah', 'Univerzální PvM volba');
      Pridej('Náramek', 'Silný proti příšerám', 'Max. HP', 'Magická odolnost', 'Pro bossy případně více odolnosti');
      Pridej('Náušnice', 'Silný proti příšerám', 'Odolnost dle oblasti', 'Síla / HP', 'Záleží na dostupných bonusech serveru');
      Pridej('Boty', 'Max. HP', 'Kritický zásah', 'Odolnost proti šípům', 'Pro dungeony uprav podle nepřátel');
    end
    else
    begin
      Pridej('Zbraň', 'Silný proti pololidem', 'Průměrná / schopnostní škoda', 'Kritický / průnikový zásah', 'Záleží na typu zbraně a buildu');
      Pridej('Brnění', 'Max. HP', 'Odolnost proti pololidem', 'Magická odolnost', 'Základ pro přežití v soubojích');
      Pridej('Helma', 'Odolnost proti pololidem', 'Magická odolnost', 'Rychlost útoku / otrava', 'Podle protivníků a povolání');
      Pridej('Štít', 'Odolnost proti pololidem', 'Blokování útoků', 'Odolnost proti omráčení', 'Kombinuj odolnosti podle soupeřů');
      Pridej('Náhrdelník', 'Max. HP', 'Odolnost proti pololidem', 'Kritický / průnikový zásah', 'Útočné či obranné zaměření');
      Pridej('Náramek', 'Odolnost proti pololidem', 'Magická odolnost', 'Max. HP', 'Proti magii preferuj magickou odolnost');
      Pridej('Náušnice', 'Odolnost proti pololidem', 'Odolnost proti šípům', 'Síla / HP', 'Dolaď podle nejčastějších soupeřů');
      Pridej('Boty', 'Max. HP', 'Odolnost proti pololidem', 'Kritický / průnikový zásah', 'Pohyb a přežití v PvP');
    end;
  finally
    lvDoporuceni.Items.EndUpdate;
  end;
  if LevelIndex <= 1 then
    lblPoznamka.Caption := 'Tip: Na tomto levelu používej přehled jako základ, ale výbavu nepřetáčej draze. Konkrétní názvy a dostupnost bonusů ověř ve hře.'
  else if LevelIndex >= 4 then
    lblPoznamka.Caption := 'Endgame: bonusy proti konkrétní rase monster nebo konkrétní odolnosti často převáží nad univerzální sestavou. Ověř limity serveru.'
  else
    lblPoznamka.Caption := 'Pořadí je orientační. Dostupné bonusy, jejich síla i nejlepší kombinace se mohou lišit podle nastavení TRITON serveru.';
end;

end.

