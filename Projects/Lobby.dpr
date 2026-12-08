program Lobby;

uses
  Vcl.Forms,
  tLobby in 'tLobby.pas' {LobbyForm},
  tDochazka in 'tDochazka.pas' {Form1},
  tEventy in 'tEventy.pas' {FormEventy},
  tHerbareni in 'tHerbareni.pas' {SecondaryForm},
  Vcl.Themes,
  Vcl.Styles,
  tVylepsovani in 'tVylepsovani.pas' {frmVylepsovani},
  tBug in 'tBug.pas' {FormBug},
  tElementy in 'tElementy.pas' {ElementyForm},
  tRuny in 'tRuny.pas' {Form2};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'Lobby';
  TStyleManager.TrySetStyle('Aqua Light Slate');
  Application.CreateForm(TLobbyForm, LobbyForm);
  Application.CreateForm(TForm1, Form1);
  Application.CreateForm(TFormEventy, FormEventy);
  Application.CreateForm(TSecondaryForm, SecondaryForm);
  Application.CreateForm(TfrmVylepsovani, frmVylepsovani);
  Application.CreateForm(TfrmVylepsovani, frmVylepsovani);
  Application.CreateForm(TFormBug, FormBug);
  Application.CreateForm(TElementyForm, ElementyForm);
  Application.CreateForm(TfRuny, fRuny);
  Application.OnException := FormBug.HandleApplicationException;
  Application.Run;
end.
