unit tVylepsovani;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, System.Generics.Collections, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls,
  Vcl.ImgList, Vcl.Clipbrd, System.ImageList;

type
  TSurovinaItem = record
    Nazev: string;
    PocetNaKrok: Int64;
  end;

  TUrovenVylepseni = record
    StupenPoVylepseni: Integer; // 1 = z +0 na +1, ..., 9 = z +8 na +9, 10 = Překov
    Suroviny: TArray<TSurovinaItem>;
  end;

  TSadaPredmetu = record
    Nazev: string;
    MinStupen: Integer;
    MaxStupen: Integer;
    Urovne: TArray<TUrovenVylepseni>;
  end;

  TfrmVylepsovani = class(TForm)
    pnlNastaveni: TPanel;
    lblTyp: TLabel;
    cbmSadaPredmetu: TComboBox;
    cmbTypPredmetu: TComboBox;
    lblOd: TLabel;
    lblDo: TLabel;
    btnVypocitat: TButton;
    btnKopirovat: TButton;
    lvVysledek: TListView;
    ilSuroviny: TImageList;
    cmbStupenDo: TComboBox;
    cmbStupenOd: TComboBox;
    lblCopyright: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure btnVypocitatClick(Sender: TObject);
    procedure btnKopirovatClick(Sender: TObject);
    procedure ZmenaParametru(Sender: TObject);
  private
    FSady: TArray<TSadaPredmetu>;
    procedure NaplnRecepty;
    procedure NaplnTypyPredmetu;
    procedure NaplnRozsahStupnu;
    procedure VypocitejAZobraz;
    function PopisStupne(AStupen: Integer): string;
    function IndexIkonkyProSurovinu(const ANazev: string): Integer;
    function FormatujMnozstvi(const ANazev: string; AHodnota: Int64): string;
  public
  end;

var
  frmVylepsovani: TfrmVylepsovani;

implementation

{$R *.dfm}

function Surovina(const ANazev: string; APocet: Int64): TSurovinaItem;
begin
  Result.Nazev := ANazev;
  Result.PocetNaKrok := APocet;
end;

function Uroven(AStupenPo: Integer; const ASuroviny: array of TSurovinaItem): TUrovenVylepseni;
var
  i: Integer;
begin
  Result.StupenPoVylepseni := AStupenPo;
  SetLength(Result.Suroviny, Length(ASuroviny));
  for i := 0 to High(ASuroviny) do
    Result.Suroviny[i] := ASuroviny[i];
end;

function VytvorUrovneSmaragdovy: TArray<TUrovenVylepseni>;
begin
  Result := nil;
end;

function VytvorUrovneSafirovy: TArray<TUrovenVylepseni>;
begin
  Result := nil;
end;

function VytvorUrovneObsidian: TArray<TUrovenVylepseni>;
begin
  Result := [
    Uroven(1, [
      Surovina('Zlatý pouštní klíč', 20),
      Surovina('Zlatá cihla', 20),
      Surovina('Zlatý křišťál', 20),
      Surovina('Zlatý meč', 14),
      Surovina('Zlatý drahokam', 14),
      Surovina('Zlatý krumpáč', 14),
      Surovina('Yang', 135000000000)
    ]),
    Uroven(2, [
      Surovina('Zlatý pouštní klíč', 30),
      Surovina('Zlatá cihla', 30),
      Surovina('Zlatý křišťál', 30),
      Surovina('Zlatý meč', 18),
      Surovina('Zlatý drahokam', 18),
      Surovina('Zlatý krumpáč', 18),
      Surovina('Yang', 150000000000)
    ]),
    Uroven(3, [
      Surovina('Zlatý pouštní klíč', 40),
      Surovina('Zlatá cihla', 40),
      Surovina('Zlatý křišťál', 40),
      Surovina('Zlatý meč', 22),
      Surovina('Zlatý drahokam', 22),
      Surovina('Zlatý krumpáč', 22),
      Surovina('Yang', 165000000000)
    ]),
    Uroven(4, [
      Surovina('Zlatý pouštní klíč', 50),
      Surovina('Zlatá cihla', 50),
      Surovina('Zlatý křišťál', 50),
      Surovina('Zlatý meč', 26),
      Surovina('Zlatý drahokam', 26),
      Surovina('Zlatý krumpáč', 26),
      Surovina('Yang', 180000000000)
    ]),
    Uroven(5, [
      Surovina('Zlatá mince', 100),
      Surovina('Zlatá truhla', 20),
      Surovina('Krev zlatého draka', 5),
      Surovina('Yang', 195000000000)
    ]),
    Uroven(6, [
      Surovina('Zlatá mince', 150),
      Surovina('Zlatá truhla', 25),
      Surovina('Krev zlatého draka', 10),
      Surovina('Yang', 210000000000)
    ]),
    Uroven(7, [
      Surovina('Zlatá mince', 200),
      Surovina('Zlatá truhla', 30),
      Surovina('Krev zlatého draka', 15),
      Surovina('Zelená perla', 25),
      Surovina('Yang', 225000000000)
    ]),
    Uroven(8, [
      Surovina('Zlatá mince', 250),
      Surovina('Zlatá truhla', 35),
      Surovina('Krev zlatého draka', 20),
      Surovina('Fialová perla', 25),
      Surovina('Yang', 240000000000)
    ]),
    Uroven(9, [
      Surovina('Zlatá mince', 300),
      Surovina('Zlatá truhla', 40),
      Surovina('Krev zlatého draka', 25),
      Surovina('Černá perla', 25),
      Surovina('Yang', 255000000000)
    ]),
    Uroven(10, [ // Překov
      Surovina('Škorpioní noha', 200),
      Surovina('Ocas škorpiona', 20),
      Surovina('Klepeta škorpiona', 7),
      Surovina('Jehla škorpiona', 1),
      Surovina('Yang', 750000000000)
    ])
  ];
end;

function VytvorUrovneRytirska: TArray<TUrovenVylepseni>;
begin
  Result := [
    Uroven(1, [
      Surovina('Lebka vůdce gnollů', 60),
      Surovina('Gnollí tesák', 400),
      Surovina('Zelená perla', 25),
      Surovina('Yang', 400000000000)
    ]),
    Uroven(2, [
      Surovina('Lebka vůdce gnollů', 75),
      Surovina('Gnollí tesák', 800),
      Surovina('Fialová perla', 25),
      Surovina('Yang', 440000000000)
    ]),
    Uroven(3, [
      Surovina('Lebka vůdce gnollů', 90),
      Surovina('Gnollí tesák', 1200),
      Surovina('Černá perla', 25),
      Surovina('Yang', 470000000000)
    ]),
    Uroven(4, [
      Surovina('Měšec rubínů', 60),
      Surovina('Lopata', 400),
      Surovina('Zelená perla', 30),
      Surovina('Yang', 520000000000)
    ]),
    Uroven(5, [
      Surovina('Měšec rubínů', 75),
      Surovina('Lopata', 800),
      Surovina('Fialová perla', 30),
      Surovina('Yang', 560000000000)
    ]),
    Uroven(6, [
      Surovina('Měšec rubínů', 90),
      Surovina('Lopata', 1200),
      Surovina('Černá perla', 30),
      Surovina('Yang', 600000000000)
    ]),
    Uroven(7, [
      Surovina('Škorpioní noha', 200),
      Surovina('Ocas škorpiona', 20),
      Surovina('Klepeta škorpiona', 7),
      Surovina('Jehla škorpiona', 1),
      Surovina('Zelená perla', 35),
      Surovina('Yang', 640000000000)
    ]),
    Uroven(8, [
      Surovina('Škorpioní noha', 400),
      Surovina('Ocas škorpiona', 40),
      Surovina('Klepeta škorpiona', 14),
      Surovina('Jehla škorpiona', 2),
      Surovina('Fialová perla', 35),
      Surovina('Yang', 680000000000)
    ]),
    Uroven(9, [
      Surovina('Škorpioní noha', 600),
      Surovina('Ocas škorpiona', 60),
      Surovina('Klepeta škorpiona', 21),
      Surovina('Jehla škorpiona', 3),
      Surovina('Černá perla', 35),
      Surovina('Yang', 720000000000)
    ]),
    Uroven(10, [ // Překov
      Surovina('Kámen smrti', 500),
      Surovina('Kámen pohlcení', 20),
      Surovina('Kámen utrpení', 2),
      Surovina('Kámen marnosti', 15),
      Surovina('Yang', 1000000000000)
    ])
  ];
end;

function VytvorUrovnePozlacena: TArray<TUrovenVylepseni>;
begin
  Result := [
    Uroven(1, [
      Surovina('Modrý krystal katakomb', 50),
      Surovina('Oranžový krystal katakomb', 50),
      Surovina('Zelený krystal katakomb', 50),
      Surovina('Kámen mága smrti', 40),
      Surovina('Kámen zuřivosti', 40),
      Surovina('Yang', 600000000000)
    ]),
    Uroven(2, [
      Surovina('Modrý krystal katakomb', 60),
      Surovina('Oranžový krystal katakomb', 60),
      Surovina('Zelený krystal katakomb', 60),
      Surovina('Kámen mága smrti', 50),
      Surovina('Kámen zuřivosti', 50),
      Surovina('Yang', 675000000000)
    ]),
    Uroven(3, [
      Surovina('Modrý krystal katakomb', 70),
      Surovina('Oranžový krystal katakomb', 70),
      Surovina('Zelený krystal katakomb', 70),
      Surovina('Kámen mága smrti', 60),
      Surovina('Kámen zuřivosti', 60),
      Surovina('Yang', 750000000000)
    ]),
    Uroven(4, [
      Surovina('Modrý krystal katakomb', 80),
      Surovina('Oranžový krystal katakomb', 80),
      Surovina('Zelený krystal katakomb', 80),
      Surovina('Kámen mága smrti', 70),
      Surovina('Kámen zuřivosti', 70),
      Surovina('Yang', 825000000000)
    ]),
    Uroven(5, [
      Surovina('Modrý krystal katakomb', 90),
      Surovina('Oranžový krystal katakomb', 90),
      Surovina('Zelený krystal katakomb', 90),
      Surovina('Kámen mága smrti', 80),
      Surovina('Kámen zuřivosti', 80),
      Surovina('Yang', 900000000000)
    ]),
    Uroven(6, [
      Surovina('Kámen smrti', 200),
      Surovina('Kámen pohlcení', 10),
      Surovina('Kámen utrpení', 1),
      Surovina('Kámen marnosti', 20),
      Surovina('Yang', 975000000000)
    ]),
    Uroven(7, [
      Surovina('Kámen smrti', 400),
      Surovina('Kámen pohlcení', 20),
      Surovina('Kámen utrpení', 2),
      Surovina('Kámen marnosti', 25),
      Surovina('Yang', 1050000000000)
    ]),
    Uroven(8, [
      Surovina('Kámen smrti', 600),
      Surovina('Kámen pohlcení', 30),
      Surovina('Kámen utrpení', 3),
      Surovina('Kámen marnosti', 30),
      Surovina('Yang', 1125000000000)
    ]),
    Uroven(9, [
      Surovina('Kámen smrti', 800),
      Surovina('Kámen pohlcení', 40),
      Surovina('Kámen utrpení', 4),
      Surovina('Kámen marnosti', 35),
      Surovina('Yang', 1200000000000)
    ]),
    Uroven(10, [ // Překov
      Surovina('Element ohně', 200),
      Surovina('Element blesku', 200),
      Surovina('Element větru', 200),
      Surovina('Element ledu', 200),
      Surovina('Element temnoty', 200),
      Surovina('Element země', 200),
      Surovina('Krystal dračího prince', 50),
      Surovina('Křídlo dračího prince', 30),
      Surovina('Tesák dračího krále', 30),
      Surovina('Yang', 2500000000000)
    ])
  ];
end;

function VytvorUrovneLavove: TArray<TUrovenVylepseni>;
begin
  Result := [
    Uroven(1, [
      Surovina('Element ohně', 400),
      Surovina('Element blesku', 400),
      Surovina('Element větru', 400),
      Surovina('Element ledu', 400),
      Surovina('Element temnoty', 400),
      Surovina('Element země', 400),
      Surovina('Krystal dračího prince', 100),
      Surovina('Křídlo dračího prince', 60),
      Surovina('Tesák dračího krále', 60),
      Surovina('Yang', 2250000000000)
    ]),
    Uroven(2, [
      Surovina('Element ohně', 600),
      Surovina('Element blesku', 600),
      Surovina('Element větru', 600),
      Surovina('Element ledu', 600),
      Surovina('Element temnoty', 600),
      Surovina('Element země', 600),
      Surovina('Krystal dračího prince', 150),
      Surovina('Křídlo dračího prince', 90),
      Surovina('Tesák dračího krále', 90),
      Surovina('Yang', 2375000000000)
    ]),
    Uroven(3, [
      Surovina('Element ohně', 800),
      Surovina('Element blesku', 800),
      Surovina('Element větru', 800),
      Surovina('Element ledu', 800),
      Surovina('Element temnoty', 800),
      Surovina('Element země', 800),
      Surovina('Krystal dračího prince', 200),
      Surovina('Křídlo dračího prince', 120),
      Surovina('Tesák dračího krále', 120),
      Surovina('Yang', 2500000000000)
    ]),
    Uroven(4, [
      Surovina('Element ohně', 1000),
      Surovina('Element blesku', 1000),
      Surovina('Element větru', 1000),
      Surovina('Element ledu', 1000),
      Surovina('Element temnoty', 1000),
      Surovina('Element země', 1000),
      Surovina('Krystal dračího prince', 250),
      Surovina('Křídlo dračího prince', 150),
      Surovina('Tesák dračího krále', 150),
      Surovina('Yang', 2625000000000)
    ]),
    Uroven(5, [
      Surovina('Element ohně', 1250),
      Surovina('Element blesku', 1250),
      Surovina('Element větru', 1250),
      Surovina('Element ledu', 1250),
      Surovina('Element temnoty', 1250),
      Surovina('Element země', 1250),
      Surovina('Krystal dračího prince', 300),
      Surovina('Křídlo dračího prince', 180),
      Surovina('Tesák dračího krále', 180),
      Surovina('Yang', 2750000000000)
    ]),
    Uroven(6, [
      Surovina('Element ohně', 1500),
      Surovina('Element blesku', 1500),
      Surovina('Element větru', 1500),
      Surovina('Element ledu', 1500),
      Surovina('Element temnoty', 1500),
      Surovina('Element země', 1500),
      Surovina('Krystal dračího prince', 350),
      Surovina('Křídlo dračího prince', 210),
      Surovina('Tesák dračího krále', 210),
      Surovina('Yang', 2875000000000)
    ]),
    Uroven(7, [
      Surovina('Element ohně', 1800),
      Surovina('Element blesku', 1800),
      Surovina('Element větru', 1800),
      Surovina('Element ledu', 1800),
      Surovina('Element temnoty', 1800),
      Surovina('Element země', 1800),
      Surovina('Krystal dračího prince', 400),
      Surovina('Křídlo dračího prince', 240),
      Surovina('Tesák dračího krále', 240),
      Surovina('Yang', 3000000000000)
    ]),
    Uroven(8, [
      Surovina('Element ohně', 2100),
      Surovina('Element blesku', 2100),
      Surovina('Element větru', 2100),
      Surovina('Element ledu', 2100),
      Surovina('Element temnoty', 2100),
      Surovina('Element země', 2100),
      Surovina('Krystal dračího prince', 450),
      Surovina('Křídlo dračího prince', 270),
      Surovina('Tesák dračího krále', 270),
      Surovina('Yang', 3125000000000)
    ]),
    Uroven(9, [
      Surovina('Element ohně', 2500),
      Surovina('Element blesku', 2500),
      Surovina('Element větru', 2500),
      Surovina('Element ledu', 2500),
      Surovina('Element temnoty', 2500),
      Surovina('Element země', 2500),
      Surovina('Krystal dračího prince', 500),
      Surovina('Křídlo dračího prince', 300),
      Surovina('Tesák dračího krále', 300),
      Surovina('Yang', 3250000000000)
    ]),
    Uroven(10, [ // Překov
      Surovina('Fosílie klepeta', 100),
      Surovina('Rozbitá loďka', 100),
      Surovina('Zub prastarého orka', 100),
      Surovina('Sekera goblina', 100),
      Surovina('Kormidlo černé perly', 100),
      Surovina('cor draconis', 50),
      Surovina('Yang', 10000000000000)
    ])
  ];
end;

function VytvorUrovneUplnkove: TArray<TUrovenVylepseni>;
begin
  Result := [
    Uroven(1, [
      Surovina('Fosílie klepeta', 105),
      Surovina('Rozbitá loďka', 105),
      Surovina('Zub prastarého orka', 105),
      Surovina('Sekera goblina', 105),
      Surovina('Kormidlo černé perly', 105),
      Surovina('Fénixovo vejce', 25),
      Surovina('Yang', 4500000000000)
    ]),
    Uroven(2, [
      Surovina('Fosílie klepeta', 120),
      Surovina('Rozbitá loďka', 120),
      Surovina('Zub prastarého orka', 120),
      Surovina('Sekera goblina', 120),
      Surovina('Kormidlo černé perly', 120),
      Surovina('Klepeta krabího vůdce', 20),
      Surovina('Plotev giganta', 20),
      Surovina('Helma goblina', 20),
      Surovina('Pánev kuchařky', 20),
      Surovina('Fénixovo vejce', 30),
      Surovina('Yang', 4750000000000)
    ]),
    Uroven(3, [
      Surovina('Fosílie klepeta', 135),
      Surovina('Rozbitá loďka', 135),
      Surovina('Zub prastarého orka', 135),
      Surovina('Sekera goblina', 135),
      Surovina('Kormidlo černé perly', 135),
      Surovina('Klepeta krabího vůdce', 30),
      Surovina('Plotev giganta', 30),
      Surovina('Helma goblina', 30),
      Surovina('Pánev kuchařky', 30),
      Surovina('Fénixovo vejce', 35),
      Surovina('Yang', 5000000000000)
    ]),
    Uroven(4, [
      Surovina('Fosílie klepeta', 150),
      Surovina('Rozbitá loďka', 150),
      Surovina('Zub prastarého orka', 150),
      Surovina('Sekera goblina', 150),
      Surovina('Kormidlo černé perly', 150),
      Surovina('Klepeta krabího vůdce', 40),
      Surovina('Plotev giganta', 40),
      Surovina('Helma goblina', 40),
      Surovina('Pánev kuchařky', 40),
      Surovina('Fénixovo vejce', 40),
      Surovina('Yang', 5250000000000)
    ]),
    Uroven(5, [
      Surovina('Fosílie klepeta', 165),
      Surovina('Rozbitá loďka', 165),
      Surovina('Zub prastarého orka', 165),
      Surovina('Sekera goblina', 165),
      Surovina('Kormidlo černé perly', 165),
      Surovina('Klepeta krabího vůdce', 50),
      Surovina('Plotev giganta', 50),
      Surovina('Helma goblina', 50),
      Surovina('Pánev kuchařky', 50),
      Surovina('Fénixovo vejce', 45),
      Surovina('Yang', 5500000000000)
    ]),
    Uroven(6, [
      Surovina('Klepeta krabího vůdce', 60),
      Surovina('Plotev giganta', 60),
      Surovina('Helma goblina', 60),
      Surovina('Pánev kuchařky', 60),
      Surovina('Pirátský poklad', 35),
      Surovina('Šavle piráta', 35),
      Surovina('Lebka goblina', 35),
      Surovina('Krabí krunýř', 35),
      Surovina('Fénixovo vejce', 50),
      Surovina('Yang', 5750000000000)
    ]),
    Uroven(7, [
      Surovina('Klepeta krabího vůdce', 70),
      Surovina('Plotev giganta', 70),
      Surovina('Helma goblina', 70),
      Surovina('Pánev kuchařky', 70),
      Surovina('Pirátský poklad', 40),
      Surovina('Šavle piráta', 40),
      Surovina('Lebka goblina', 40),
      Surovina('Krabí krunýř', 40),
      Surovina('Fénixovo vejce', 55),
      Surovina('Yang', 6000000000000)
    ]),
    Uroven(8, [
      Surovina('Klepeta krabího vůdce', 80),
      Surovina('Plotev giganta', 80),
      Surovina('Helma goblina', 80),
      Surovina('Pánev kuchařky', 80),
      Surovina('Pirátský poklad', 45),
      Surovina('Šavle piráta', 45),
      Surovina('Lebka goblina', 45),
      Surovina('Krabí krunýř', 45),
      Surovina('Fénixovo vejce', 60),
      Surovina('Yang', 6250000000000)
    ]),
    Uroven(9, [
      Surovina('Klepeta krabího vůdce', 90),
      Surovina('Plotev giganta', 90),
      Surovina('Helma goblina', 90),
      Surovina('Pánev kuchařky', 90),
      Surovina('Pirátský poklad', 50),
      Surovina('Šavle piráta', 50),
      Surovina('Lebka goblina', 50),
      Surovina('Krabí krunýř', 50),
      Surovina('Fénixovo vejce', 65),
      Surovina('Úlomek meteoritu', 1),
      Surovina('Yang', 6500000000000)
    ]),
    Uroven(10, [ // Překov
      Surovina('Kámen prastarých orků', 100),
      Surovina('Zub prastarého orka', 60),
      Surovina('Dobyvatelova sekera', 15),
      Surovina('Kámen prastaré jungle', 35),
      Surovina('Úlomek golema ohně', 200),
      Surovina('Úlomek golema ledu', 200),
      Surovina('Úlomek golema blesku', 200),
      Surovina('Úlomek golema větru', 200),
      Surovina('Úlomek golema země', 200),
      Surovina('Úlomek golema temnoty', 200),
      Surovina('Yang', 2200000000000)
    ])
  ];
end;

function VytvorUrovneCitrinove: TArray<TUrovenVylepseni>;
begin
  Result := [
    Uroven(1, [
      Surovina('Kámen prastarých orků', 125),
      Surovina('Zub prastarého orka', 75),
      Surovina('Dobyvatelova sekera', 20),
      Surovina('Kámen prastaré jungle', 40),
      Surovina('Úlomek golema ohně', 250),
      Surovina('Úlomek golema ledu', 250),
      Surovina('Úlomek golema blesku', 250),
      Surovina('Úlomek golema větru', 250),
      Surovina('Úlomek golema země', 250),
      Surovina('Úlomek golema temnoty', 250),
      Surovina('Yang', 2400000000000)
    ]),
    Uroven(2, [
      Surovina('Kámen prastarých orků', 150),
      Surovina('Zub prastarého orka', 90),
      Surovina('Dobyvatelova sekera', 25),
      Surovina('Kámen prastaré jungle', 45),
      Surovina('Úlomek golema ohně', 300),
      Surovina('Úlomek golema ledu', 300),
      Surovina('Úlomek golema blesku', 300),
      Surovina('Úlomek golema větru', 300),
      Surovina('Úlomek golema země', 300),
      Surovina('Úlomek golema temnoty', 300),
      Surovina('Yang', 2600000000000)
    ]),
    Uroven(3, [
      Surovina('Kámen prastarých orků', 175),
      Surovina('Zub prastarého orka', 105),
      Surovina('Dobyvatelova sekera', 30),
      Surovina('Kámen prastaré jungle', 50),
      Surovina('Úlomek golema ohně', 350),
      Surovina('Úlomek golema ledu', 350),
      Surovina('Úlomek golema blesku', 350),
      Surovina('Úlomek golema větru', 350),
      Surovina('Úlomek golema země', 350),
      Surovina('Úlomek golema temnoty', 350),
      Surovina('Yang', 2800000000000)
    ]),
    Uroven(4, [
      Surovina('Kámen prastarých orků', 200),
      Surovina('Zub prastarého orka', 120),
      Surovina('Dobyvatelova sekera', 35),
      Surovina('Kámen prastaré jungle', 55),
      Surovina('Úlomek golema ohně', 400),
      Surovina('Úlomek golema ledu', 400),
      Surovina('Úlomek golema blesku', 400),
      Surovina('Úlomek golema větru', 400),
      Surovina('Úlomek golema země', 400),
      Surovina('Úlomek golema temnoty', 400),
      Surovina('Yang', 3000000000000)
    ]),
    Uroven(10, [ // Překov
      Surovina('Kámen větrné energie', 250),
      Surovina('Kámen ledové energie', 250),
      Surovina('Kámen ohnivé energie', 250),
      Surovina('Kámen temné energie', 250),
      Surovina('Runa větrné sféry', 1),
      Surovina('Runa ledové sféry', 1),
      Surovina('Runa ohnivé sféry', 1),
      Surovina('Runa temné sféry', 1),
      Surovina('Yang', 10000000000000)
    ])
  ];
end;

function VytvorUrovneRozpolcene: TArray<TUrovenVylepseni>;
begin
  Result := nil;
end;

function VytvorUrovneTemneEnergie: TArray<TUrovenVylepseni>;
begin
  Result := nil;
end;

procedure TfrmVylepsovani.NaplnRecepty;
  procedure PridejSadu(const ANazev: string; AMinStupen, AMaxStupen: Integer;
    const AUrovne: TArray<TUrovenVylepseni>);
  var
    Idx: Integer;
  begin
    Idx := Length(FSady);
    SetLength(FSady, Idx + 1);
    FSady[Idx].Nazev := ANazev;
    FSady[Idx].MinStupen := AMinStupen;
    FSady[Idx].MaxStupen := AMaxStupen;
    FSady[Idx].Urovne := AUrovne;
  end;

begin
  FSady := nil;
  PridejSadu('Smaragdový', 0, 10, VytvorUrovneSmaragdovy);
  PridejSadu('Safírový', 0, 10, VytvorUrovneSafirovy);
  PridejSadu('Obsidiánové', 0, 10, VytvorUrovneObsidian);
  PridejSadu('Rytířské', 0, 10, VytvorUrovneRytirska);
  PridejSadu('Pozlacené', 0, 10, VytvorUrovnePozlacena);
  PridejSadu('Lávové', 0, 10, VytvorUrovneLavove);
  PridejSadu('Úplňkové', 0, 10, VytvorUrovneUplnkove);
  PridejSadu('Citrínové', 0, 5, VytvorUrovneCitrinove);
  PridejSadu('Rozpolcené', 0, 10, VytvorUrovneRozpolcene);
  PridejSadu('Temné energie', 0, 10, VytvorUrovneTemneEnergie);
end;

procedure TfrmVylepsovani.NaplnTypyPredmetu;
begin
  cmbTypPredmetu.Items.BeginUpdate;
  try
    cmbTypPredmetu.Items.Clear;
    cmbTypPredmetu.Items.Add('Helma');
    cmbTypPredmetu.Items.Add('Štít');
    cmbTypPredmetu.Items.Add('Náušnice');
    cmbTypPredmetu.Items.Add('Náramek');
    cmbTypPredmetu.Items.Add('Náhrdelník');
    cmbTypPredmetu.Items.Add('Boty');
  finally
    cmbTypPredmetu.Items.EndUpdate;
  end;

  if cmbTypPredmetu.Items.Count > 0 then
    cmbTypPredmetu.ItemIndex := 0;
end;

procedure TfrmVylepsovani.FormCreate(Sender: TObject);
var
  i: Integer;
  Col: TListColumn;
begin
  lvVysledek.ViewStyle := vsReport;
  lvVysledek.RowSelect := True;
  lvVysledek.GridLines := True;
  lvVysledek.ReadOnly := True;
  lvVysledek.SmallImages := ilSuroviny;

  lvVysledek.Columns.Clear;
  Col := lvVysledek.Columns.Add;
  Col.Caption := 'Surovina';
  Col.Width := 320;

  Col := lvVysledek.Columns.Add;
  Col.Caption := 'Celkem potřebuješ';
  Col.Width := 180;
  Col.Alignment := taRightJustify;

  NaplnRecepty;
  NaplnTypyPredmetu;

  cbmSadaPredmetu.Items.Clear;
  for i := 0 to High(FSady) do
    cbmSadaPredmetu.Items.Add(FSady[i].Nazev);

  if cbmSadaPredmetu.Items.Count > 0 then
    cbmSadaPredmetu.ItemIndex := 0;

  NaplnRozsahStupnu;
  VypocitejAZobraz;
end;

function TfrmVylepsovani.PopisStupne(AStupen: Integer): string;
begin
  if AStupen = 10 then
    Result := 'Překov'
  else
    Result := Format('+%d', [AStupen]);
end;

procedure TfrmVylepsovani.NaplnRozsahStupnu;
var
  Idx, Stupen, PredchoziOd, PredchoziDo: Integer;
begin
  Idx := cbmSadaPredmetu.ItemIndex;
  if (Idx < 0) or (Idx > High(FSady)) then
    Exit;

  PredchoziOd := FSady[Idx].MinStupen;
  if cmbStupenOd.ItemIndex >= 0 then
    PredchoziOd := Integer(cmbStupenOd.Items.Objects[cmbStupenOd.ItemIndex]);

  PredchoziDo := FSady[Idx].MaxStupen;
  if cmbStupenDo.ItemIndex >= 0 then
    PredchoziDo := Integer(cmbStupenDo.Items.Objects[cmbStupenDo.ItemIndex]);

  cmbStupenOd.Items.BeginUpdate;
  try
    cmbStupenOd.Items.Clear;
    for Stupen := FSady[Idx].MinStupen to FSady[Idx].MaxStupen - 1 do
      cmbStupenOd.Items.AddObject(PopisStupne(Stupen), TObject(Stupen));
  finally
    cmbStupenOd.Items.EndUpdate;
  end;

  cmbStupenDo.Items.BeginUpdate;
  try
    cmbStupenDo.Items.Clear;
    for Stupen := FSady[Idx].MinStupen + 1 to FSady[Idx].MaxStupen do
      cmbStupenDo.Items.AddObject(PopisStupne(Stupen), TObject(Stupen));
  finally
    cmbStupenDo.Items.EndUpdate;
  end;

  if cmbStupenOd.Items.Count > 0 then
  begin
    Idx := cmbStupenOd.Items.IndexOfObject(TObject(PredchoziOd));
    if Idx >= 0 then
      cmbStupenOd.ItemIndex := Idx
    else
      cmbStupenOd.ItemIndex := 0;
  end;

  if cmbStupenDo.Items.Count > 0 then
  begin
    Idx := cmbStupenDo.Items.IndexOfObject(TObject(PredchoziDo));
    if Idx >= 0 then
      cmbStupenDo.ItemIndex := Idx
    else
      cmbStupenDo.ItemIndex := cmbStupenDo.Items.Count - 1;
  end;
end;

function TfrmVylepsovani.IndexIkonkyProSurovinu(const ANazev: string): Integer;
begin
  if SameText(ANazev, 'Modrý krystal katakomb') then
    Result := 0
  else if SameText(ANazev, 'Oranžový krystal katakomb') then
    Result := 1
  else if SameText(ANazev, 'Zelený krystal katakomb') then
    Result := 2
  else if SameText(ANazev, 'Kámen mága smrti') then
    Result := 3
  else if SameText(ANazev, 'Kámen zuřivosti') then
    Result := 4
  else if SameText(ANazev, 'Kámen smrti') then
    Result := 5
  else if SameText(ANazev, 'Kámen pohlcení') then
    Result := 6
  else if SameText(ANazev, 'Kámen utrpení') then
    Result := 7
  else if SameText(ANazev, 'Kámen marnosti') then
    Result := 8
  else if SameText(ANazev, 'Yang') then
    Result := 9
  else if SameText(ANazev, 'Černá perla') then
    Result := 10
  else if SameText(ANazev, 'Fialová perla') then
    Result := 11
  else if SameText(ANazev, 'Zelená perla') then
    Result := 12
  else if SameText(ANazev, 'Gnollí tesák') then
    Result := 13
  else if SameText(ANazev, 'Lebka vůdce gnollů') then
    Result := 14
  else if SameText(ANazev, 'Lopata') then
    Result := 15
  else if SameText(ANazev, 'Jehla škorpiona') then
    Result := 16
  else if SameText(ANazev, 'Klepeta škorpiona') then
    Result := 17
  else if SameText(ANazev, 'Ocas škorpiona') then
    Result := 18
  else if SameText(ANazev, 'Škorpioní noha') then
    Result := 19
  else if SameText(ANazev, 'Krev zlatého draka') then
    Result := 20
  else if SameText(ANazev, 'Zlatá mince') then
    Result := 21
  else if SameText(ANazev, 'Zlatá truhla') then
    Result := 22
  else if SameText(ANazev, 'Zlatá cihla') then
    Result := 23
  else if SameText(ANazev, 'Zlatý drahokam') then
    Result := 24
  else if SameText(ANazev, 'Zlatý krumpáč') then
    Result := 25
  else if SameText(ANazev, 'Zlatý křišťál') then
    Result := 26
  else if SameText(ANazev, 'Zlatý meč') then
    Result := 27
  else if SameText(ANazev, 'Zlatý pouštní klíč') then
    Result := 28
  else if SameText(ANazev, 'Element ohně') then
    Result := 29
  else if SameText(ANazev, 'Element blesku') then
    Result := 30
  else if SameText(ANazev, 'Element větru') then
    Result := 31
  else if SameText(ANazev, 'Element ledu') then
    Result := 32
  else if SameText(ANazev, 'Element temnoty') then
    Result := 33
  else if SameText(ANazev, 'Element země') then
    Result := 34
  else if SameText(ANazev, 'Krystal dračího prince') then
    Result := 35
  else if SameText(ANazev, 'Křídlo dračího prince') then
    Result := 36
  else if SameText(ANazev, 'Tesák dračího krále') then
    Result := 37
  else if SameText(ANazev, 'Měšec rubínů') then
    Result := 38
else if SameText(ANazev, 'Fosílie klepeta') then
    Result := 39
  else if SameText(ANazev, 'Rozbitá loďka') then
    Result := 40
  else if SameText(ANazev, 'Zub prastarého orka') then
    Result := 41
  else if SameText(ANazev, 'Sekera goblina') then
    Result := 42
  else if SameText(ANazev, 'Kormidlo černé perly') then
    Result := 43
  else if SameText(ANazev, 'cor draconis') then
    Result := 44
  else if SameText(ANazev, 'Fénixovo vejce') then
    Result := 45
  else if SameText(ANazev, 'Klepeta krabího vůdce') then
    Result := 46
  else if SameText(ANazev, 'Plotev giganta') then
    Result := 47
  else if SameText(ANazev, 'Helma goblina') then
    Result := 48
  else if SameText(ANazev, 'Pánev kuchařky') then
    Result := 49
  else if SameText(ANazev, 'Pirátský poklad') then
    Result := 50
  else if SameText(ANazev, 'Šavle piráta') then
    Result := 51
  else if SameText(ANazev, 'Lebka goblina') then
    Result := 52
  else if SameText(ANazev, 'Krabí krunýř') then
    Result := 53
  else if SameText(ANazev, 'Úlomek meteoritu') then
    Result := 54
  else if SameText(ANazev, 'Kámen prastarých orků') then
    Result := 55
  else if SameText(ANazev, 'Dobyvatelova sekera') then
    Result := 56
  else if SameText(ANazev, 'Kámen prastaré jungle') then
    Result := 57
  else if SameText(ANazev, 'Úlomek golema ohně') then
    Result := 58
  else if SameText(ANazev, 'Úlomek golema ledu') then
    Result := 59
  else if SameText(ANazev, 'Úlomek golema blesku') then
    Result := 60
  else if SameText(ANazev, 'Úlomek golema větru') then
    Result := 61
  else if SameText(ANazev, 'Úlomek golema země') then
    Result := 62
  else if SameText(ANazev, 'Úlomek golema temnoty') then
    Result := 63
  else if SameText(ANazev, 'Kámen větrné energie') then
    Result := 64
  else if SameText(ANazev, 'Kámen ledové energie') then
    Result := 65
  else if SameText(ANazev, 'Kámen ohnivé energie') then
    Result := 66
  else if SameText(ANazev, 'Kámen temné energie') then
    Result := 67
  else if SameText(ANazev, 'Runa větrné sféry') then
    Result := 68
  else if SameText(ANazev, 'Runa ledové sféry') then
    Result := 69
  else if SameText(ANazev, 'Runa ohnivé sféry') then
    Result := 70
  else if SameText(ANazev, 'Runa temné sféry') then
    Result := 71
  else
    Result := -1;
end;

function TfrmVylepsovani.FormatujMnozstvi(const ANazev: string; AHodnota: Int64): string;
var
  HodnotaB: Double;
  TextB: string;
begin
  if SameText(ANazev, 'Yang') then
  begin
    HodnotaB := AHodnota / 1000000000000.0;
    TextB := FormatFloat('0.###', HodnotaB);
    Result := TextB + 'B';
  end
  else
    Result := FormatFloat('#,##0', AHodnota) + ' ks';
end;

procedure TfrmVylepsovani.ZmenaParametru(Sender: TObject);
begin
  if Sender = cbmSadaPredmetu then
    NaplnRozsahStupnu;
  VypocitejAZobraz;
end;

procedure TfrmVylepsovani.btnVypocitatClick(Sender: TObject);
begin
  VypocitejAZobraz;
end;

procedure TfrmVylepsovani.btnKopirovatClick(Sender: TObject);
var
  SL: TStringList;
  Item: TListItem;
begin
  SL := TStringList.Create;
  try
    SL.Add(Format('%s - %s | %s -> %s', [
      cbmSadaPredmetu.Text,
      cmbTypPredmetu.Text,
      cmbStupenOd.Text,
      cmbStupenDo.Text
    ]));

    for Item in lvVysledek.Items do
      if Item.SubItems.Count > 0 then
        SL.Add(Format('- %s: %s', [Item.Caption, Item.SubItems[0]]));

    Clipboard.AsText := SL.Text;
  finally
    SL.Free;
  end;
end;

procedure TfrmVylepsovani.VypocitejAZobraz;
var
  IdxSada, StupenOd, StupenDo, Krok, i: Integer;
  Soucty: TDictionary<string, Int64>;
  Poradi: TList<string>;
  Urov: TUrovenVylepseni;
  Sur: TSurovinaItem;
  NazevSur: string;
  Item: TListItem;
begin
  IdxSada := cbmSadaPredmetu.ItemIndex;
  if (IdxSada < 0) or (IdxSada > High(FSady)) then
    Exit;

  if cmbTypPredmetu.ItemIndex < 0 then
    Exit;

  if (cmbStupenOd.ItemIndex < 0) or (cmbStupenDo.ItemIndex < 0) then
    Exit;

  StupenOd := Integer(cmbStupenOd.Items.Objects[cmbStupenOd.ItemIndex]);
  StupenDo := Integer(cmbStupenDo.Items.Objects[cmbStupenDo.ItemIndex]);

  lvVysledek.Items.BeginUpdate;
  try
    lvVysledek.Items.Clear;

    if StupenDo <= StupenOd then
    begin
      Item := lvVysledek.Items.Add;
      Item.ImageIndex := -1;
      Item.Caption := 'Stupeň "Do" musí být vyšší než "Od"';
      Exit;
    end;

    Soucty := TDictionary<string, Int64>.Create;
    Poradi := TList<string>.Create;
    try
      for Krok := StupenOd + 1 to StupenDo do
      begin
        for i := 0 to High(FSady[IdxSada].Urovne) do
        begin
          Urov := FSady[IdxSada].Urovne[i];
          if Urov.StupenPoVylepseni = Krok then
          begin
            for Sur in Urov.Suroviny do
            begin
              if Soucty.ContainsKey(Sur.Nazev) then
                Soucty[Sur.Nazev] := Soucty[Sur.Nazev] + Sur.PocetNaKrok
              else
              begin
                Soucty.Add(Sur.Nazev, Sur.PocetNaKrok);
                Poradi.Add(Sur.Nazev);
              end;
            end;
            Break;
          end;
        end;
      end;

      if Poradi.Count = 0 then
      begin
        Item := lvVysledek.Items.Add;
        Item.ImageIndex := -1;
        Item.Caption := 'Pro zvolený rozsah nejsou definované suroviny';
        Exit;
      end;

      for NazevSur in Poradi do
      begin
        Item := lvVysledek.Items.Add;
        Item.ImageIndex := IndexIkonkyProSurovinu(NazevSur);
        Item.Caption := NazevSur;
        Item.SubItems.Add(FormatujMnozstvi(NazevSur, Soucty[NazevSur]));
      end;
    finally
      Poradi.Free;
      Soucty.Free;
    end;
  finally
    lvVysledek.Items.EndUpdate;
  end;
end;

end.
