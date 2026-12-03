object LobbyForm: TLobbyForm
  Left = 0
  Top = 0
  Caption = 'Lobby'
  ClientHeight = 374
  ClientWidth = 347
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OnCloseQuery = FormCloseQuery
  TextHeight = 13
  object lblUpdateStatus: TLabel
    Left = 96
    Top = 303
    Width = 3
    Height = 13
  end
  object btnDochazka: TButton
    Left = 24
    Top = 17
    Width = 121
    Height = 41
    Caption = 'Doch'#225'zka'
    TabOrder = 0
    OnClick = btnDochazkaClick
  end
  object btnHerbareni: TButton
    Left = 200
    Top = 88
    Width = 121
    Height = 41
    Caption = 'Herba'#345'en'#237
    TabOrder = 1
    OnClick = btnHerbareniClick
  end
  object btnEventy: TButton
    Left = 200
    Top = 17
    Width = 121
    Height = 41
    Caption = 'Eventy'
    TabOrder = 2
    OnClick = btnEventyClick
  end
  object Panel1: TPanel
    Left = 0
    Top = 336
    Width = 347
    Height = 38
    Align = alBottom
    Caption = 'Copyright '#169' Hajp 2026. V'#353'echna pr'#225'va vyhrazena'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentFont = False
    TabOrder = 3
  end
  object btnAktualizovat: TButton
    Left = 0
    Top = 312
    Width = 75
    Height = 25
    Caption = 'Aktualizovat'
    TabOrder = 4
    OnClick = btnAktualizovatClick
  end
  object pbUpdate: TProgressBar
    Left = 96
    Top = 320
    Width = 145
    Height = 17
    TabOrder = 5
  end
  object btnHelper: TButton
    Left = 24
    Top = 224
    Width = 121
    Height = 41
    Caption = 'Helper'
    TabOrder = 6
    OnClick = btnHelperClick
  end
  object btnOsvicenstvi: TButton
    Left = 200
    Top = 224
    Width = 121
    Height = 41
    Caption = 'Osv'#237'censtv'#237
    TabOrder = 7
    OnClick = btnOsvicenstviClick
  end
  object btnVylepsovani: TButton
    Left = 200
    Top = 158
    Width = 121
    Height = 41
    Hint = 'WORK IN PROGRESS'
    Caption = 'Kalkul'#225'tor uppek'#13#10'WORK IN PROGRESS'
    ParentShowHint = False
    ShowHint = True
    TabOrder = 8
    OnClick = btnVylepsovaniClick
  end
  object btnBonusy: TButton
    Left = 24
    Top = 158
    Width = 121
    Height = 41
    Hint = 'WORK IN PROGRESS'
    Caption = 'Bonusy'#13#10'WORK IN PROGRESS'
    Enabled = False
    ParentShowHint = False
    ShowHint = True
    TabOrder = 9
    OnClick = btnBonusyClick
  end
  object btnMazel: TButton
    Left = 24
    Top = 88
    Width = 121
    Height = 41
    Caption = 'Krmen'#237' mazl'#237#269'ka'
    TabOrder = 10
    OnClick = btnMazelClick
  end
  object Timer1: TTimer
    OnTimer = Timer1Timer
    Left = 144
    Top = 96
  end
  object TrayIcon1: TTrayIcon
    OnDblClick = TrayIcon1DblClick
    Left = 128
    Top = 272
  end
  object PopupMenu1: TPopupMenu
    Left = 224
    Top = 272
  end
  object ApplicationEvents1: TApplicationEvents
    OnMinimize = ApplicationEvents1Minimize
    Left = 24
    Top = 272
  end
end
