object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'TRITON - Doch'#225'zka'
  ClientHeight = 564
  ClientWidth = 1120
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 14
  object PanelTop: TPanel
    Left = 0
    Top = 0
    Width = 1120
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    DesignSize = (
      1120
      50)
    object lblTyden: TLabel
      Left = 12
      Top = 17
      Width = 39
      Height = 14
      Caption = 'T'#253'den:'
    end
    object lblRezim: TLabel
      Left = 805
      Top = 17
      Width = 108
      Height = 15
      Caption = 'Re'#382'im: Jen ke '#269'ten'#237
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clMaroon
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblObtiznost: TLabel
      Left = 595
      Top = 17
      Width = 56
      Height = 14
      Caption = 'Obt'#237#382'nost:'
    end
    object cbTydny: TComboBox
      Left = 55
      Top = 14
      Width = 115
      Height = 22
      Style = csDropDownList
      TabOrder = 0
      OnChange = cbTydnyChange
    end
    object btnNovyTyden: TButton
      Left = 176
      Top = 13
      Width = 86
      Height = 25
      Caption = '+ Nov'#253' t'#253'den'
      TabOrder = 1
      OnClick = btnNovyTydenClick
    end
    object btnSync: TButton
      Left = 268
      Top = 13
      Width = 96
      Height = 25
      Caption = 'Na'#269#237'st z cloudu'
      TabOrder = 2
      OnClick = btnSyncClick
    end
    object chkAutoSync: TCheckBox
      Left = 370
      Top = 17
      Width = 100
      Height = 17
      Caption = 'Auto-sync (5s)'
      Checked = True
      State = cbChecked
      TabOrder = 3
      OnClick = chkAutoSyncClick
    end
    object btnOdemknout: TButton
      Left = 474
      Top = 13
      Width = 113
      Height = 25
      Caption = 'Odemknout '#250'pravy'
      TabOrder = 4
      OnClick = btnOdemknoutClick
    end
    object cbObtiznost: TComboBox
      Left = 654
      Top = 14
      Width = 142
      Height = 22
      Style = csDropDownList
      TabOrder = 5
    end
    object btnDiscord: TButton
      Left = 960
      Top = 13
      Width = 148
      Height = 25
      Anchors = [akTop, akRight]
      Caption = 'Kopirovat pro Discord'
      TabOrder = 6
      OnClick = btnDiscordClick
    end
  end
  object PanelBottom: TPanel
    Left = 0
    Top = 514
    Width = 1120
    Height = 50
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    DesignSize = (
      1120
      50)
    object lblStav: TLabel
      Left = 420
      Top = 17
      Width = 89
      Height = 14
      Caption = 'Stav: P'#345'ipraveno'
    end
    object Label1: TLabel
      Left = 899
      Top = 24
      Width = 209
      Height = 14
      Anchors = [akTop, akRight]
      Caption = 'Aplikaci vytvo'#345'il Hajp pro cech TRITON'
    end
    object edtNovyClen: TEdit
      Left = 12
      Top = 14
      Width = 170
      Height = 22
      TabOrder = 0
      TextHint = 'Jm'#233'no nov'#233'ho '#269'lena...'
    end
    object btnPridatClena: TButton
      Left = 188
      Top = 13
      Width = 95
      Height = 25
      Caption = 'P'#345'idat '#269'lena'
      TabOrder = 1
      OnClick = btnPridatClenaClick
    end
    object btnSmazatClena: TButton
      Left = 289
      Top = 13
      Width = 105
      Height = 25
      Caption = 'Odebrat vybran'#233'ho'
      TabOrder = 2
      OnClick = btnSmazatClenaClick
    end
  end
  object GridDochazka: TStringGrid
    Left = 0
    Top = 50
    Width = 1120
    Height = 464
    Align = alClient
    ColCount = 12
    DefaultRowHeight = 26
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect]
    TabOrder = 2
    OnDrawCell = GridDochazkaDrawCell
    OnMouseDown = GridDochazkaMouseDown
  end
  object TimerSync: TTimer
    Interval = 5000
    OnTimer = TimerSyncTimer
    Left = 452
    Top = 12
  end
end
