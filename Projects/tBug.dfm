object FormBug: TFormBug
  Left = 0
  Top = 0
  Caption = 'Nahl'#225'sit chybu - TRITON Lobby'
  ClientHeight = 390
  ClientWidth = 520
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object lblUpozorneni: TLabel
    Left = 16
    Top = 16
    Width = 488
    Height = 48
    AutoSize = False
    Caption = 
      'Hl'#225'sen'#237' ode'#353'le popis, verzi, syst'#233'mov'#233' a hardwarov'#233' '#250'daje, provo' +
      'zn'#237' '#250'daje TRITON Lobby (doba b'#283'hu, pracovn'#237' pam'#283#357', vl'#225'kna), scre' +
      'enshot cel'#233' obrazovky a error.log, pokud existuje.'
    WordWrap = True
  end
  object lblPopis: TLabel
    Left = 16
    Top = 75
    Width = 103
    Height = 15
    Caption = 'Popi'#353't'#283', co se stalo:'
  end
  object memPopis: TMemo
    Left = 16
    Top = 96
    Width = 488
    Height = 190
    ScrollBars = ssVertical
    TabOrder = 0
  end
  object chkSouhlas: TCheckBox
    Left = 16
    Top = 298
    Width = 488
    Height = 42
    Caption = 
      'Souhlas'#237'm s odesl'#225'n'#237'm popisu, screenshotu obrazovky, syst'#233'mov'#253'ch' +
      ', hardwarov'#253'ch a provozn'#237'ch '#250'daj'#367' aplikace a error.log p'#345'es Disc' +
      'ord.'
    TabOrder = 1
    WordWrap = True
  end
  object btnOdeslat: TButton
    Left = 296
    Top = 350
    Width = 100
    Height = 27
    Caption = 'Odeslat'
    Default = True
    TabOrder = 2
    OnClick = btnOdeslatClick
  end
  object btnZavrit: TButton
    Left = 404
    Top = 350
    Width = 100
    Height = 27
    Cancel = True
    Caption = 'Zav'#345#237't'
    ModalResult = 2
    TabOrder = 3
  end
end
