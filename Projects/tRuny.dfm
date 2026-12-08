object fRuny: TfRuny
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Kalkula'#269'ka odolnost'#237' (Runy)'
  ClientHeight = 418
  ClientWidth = 750
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object lblNadpis: TLabel
    Left = 16
    Top = 14
    Width = 250
    Height = 21
    Caption = 'Kalkula'#269'ka odolnost'#237' proti element'#367'm'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object gbHelma: TGroupBox
    Left = 16
    Top = 48
    Width = 230
    Height = 145
    Caption = 'Helma'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    object lblHelmaSlot1: TLabel
      Left = 12
      Top = 31
      Width = 10
      Height = 15
      Caption = '1.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblHelmaSlot2: TLabel
      Left = 12
      Top = 67
      Width = 10
      Height = 15
      Caption = '2.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblHelmaSlot3: TLabel
      Left = 12
      Top = 103
      Width = 10
      Height = 15
      Caption = '3.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object cbHelmaEl1: TComboBox
      Left = 28
      Top = 28
      Width = 85
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      OnChange = RunaChange
    end
    object cbHelmaRuna1: TComboBox
      Left = 119
      Top = 28
      Width = 99
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      OnChange = RunaChange
    end
    object cbHelmaEl2: TComboBox
      Left = 28
      Top = 64
      Width = 85
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
      OnChange = RunaChange
    end
    object cbHelmaRuna2: TComboBox
      Left = 119
      Top = 64
      Width = 99
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 3
      OnChange = RunaChange
    end
    object cbHelmaEl3: TComboBox
      Left = 28
      Top = 100
      Width = 85
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
      OnChange = RunaChange
    end
    object cbHelmaRuna3: TComboBox
      Left = 119
      Top = 100
      Width = 99
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 5
      OnChange = RunaChange
    end
  end
  object gbStit: TGroupBox
    Left = 260
    Top = 48
    Width = 230
    Height = 145
    Caption = #352't'#237't'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 1
    object lblStitSlot1: TLabel
      Left = 12
      Top = 31
      Width = 10
      Height = 15
      Caption = '1.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblStitSlot2: TLabel
      Left = 12
      Top = 67
      Width = 10
      Height = 15
      Caption = '2.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblStitSlot3: TLabel
      Left = 12
      Top = 103
      Width = 10
      Height = 15
      Caption = '3.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object cbStitEl1: TComboBox
      Left = 28
      Top = 28
      Width = 85
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      OnChange = RunaChange
    end
    object cbStitRuna1: TComboBox
      Left = 119
      Top = 28
      Width = 99
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      OnChange = RunaChange
    end
    object cbStitEl2: TComboBox
      Left = 28
      Top = 64
      Width = 85
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
      OnChange = RunaChange
    end
    object cbStitRuna2: TComboBox
      Left = 119
      Top = 64
      Width = 99
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 3
      OnChange = RunaChange
    end
    object cbStitEl3: TComboBox
      Left = 28
      Top = 100
      Width = 85
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
      OnChange = RunaChange
    end
    object cbStitRuna3: TComboBox
      Left = 119
      Top = 100
      Width = 99
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 5
      OnChange = RunaChange
    end
  end
  object gbBoty: TGroupBox
    Left = 504
    Top = 48
    Width = 230
    Height = 145
    Caption = 'Boty'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 2
    object lblBotySlot1: TLabel
      Left = 12
      Top = 31
      Width = 10
      Height = 15
      Caption = '1.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblBotySlot2: TLabel
      Left = 12
      Top = 67
      Width = 10
      Height = 15
      Caption = '2.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblBotySlot3: TLabel
      Left = 12
      Top = 103
      Width = 10
      Height = 15
      Caption = '3.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object cbBotyEl1: TComboBox
      Left = 28
      Top = 28
      Width = 85
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      OnChange = RunaChange
    end
    object cbBotyRuna1: TComboBox
      Left = 119
      Top = 28
      Width = 99
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      OnChange = RunaChange
    end
    object cbBotyEl2: TComboBox
      Left = 28
      Top = 64
      Width = 85
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
      OnChange = RunaChange
    end
    object cbBotyRuna2: TComboBox
      Left = 119
      Top = 64
      Width = 99
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 3
      OnChange = RunaChange
    end
    object cbBotyEl3: TComboBox
      Left = 28
      Top = 100
      Width = 85
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
      OnChange = RunaChange
    end
    object cbBotyRuna3: TComboBox
      Left = 119
      Top = 100
      Width = 99
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 5
      OnChange = RunaChange
    end
  end
  object gbBonusy: TGroupBox
    Left = 16
    Top = 202
    Width = 718
    Height = 54
    Caption = 'Dal'#353#237' odolnosti (p'#345'i'#269'te se ke v'#353'em element'#367'm)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 3
    object chkRozvoj: TCheckBox
      Left = 24
      Top = 24
      Width = 170
      Height = 17
      Caption = 'Rozvoj (+20 %)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      OnClick = RunaChange
    end
    object chkBiolog: TCheckBox
      Left = 259
      Top = 24
      Width = 170
      Height = 17
      Caption = 'Biolog (+15 %)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      OnClick = RunaChange
    end
    object chkAlcha: TCheckBox
      Left = 494
      Top = 24
      Width = 190
      Height = 17
      Caption = 'Mythic Alcha (+27 %)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
      OnClick = RunaChange
    end
  end
  object pnlVysledek: TPanel
    Left = 16
    Top = 266
    Width = 718
    Height = 95
    BevelOuter = bvLowered
    TabOrder = 4
    object lblVysledekTemnota: TLabel
      Left = 24
      Top = 22
      Width = 200
      Height = 50
      Alignment = taCenter
      AutoSize = False
      Caption = 'Odolnost temnota'#13#10'0 %'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblVysledekZeme: TLabel
      Left = 259
      Top = 22
      Width = 200
      Height = 50
      Alignment = taCenter
      AutoSize = False
      Caption = 'Odolnost zem'#283#13#10'0 %'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblVysledekLed: TLabel
      Left = 494
      Top = 22
      Width = 200
      Height = 50
      Alignment = taCenter
      AutoSize = False
      Caption = 'Odolnost led'#13#10'0 %'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object btnReset: TButton
    Left = 16
    Top = 372
    Width = 110
    Height = 32
    Caption = 'Resetovat'
    TabOrder = 5
    OnClick = btnResetClick
  end
  object btnZavrit: TButton
    Left = 624
    Top = 372
    Width = 110
    Height = 32
    Caption = 'Zav'#345#237't'
    TabOrder = 6
    OnClick = btnZavritClick
  end
end
