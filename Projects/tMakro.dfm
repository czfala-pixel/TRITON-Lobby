object FormMakro: TFormMakro
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'TRITON - Auto-Click & Makro Pomocn'#258#173'k'
  ClientHeight = 425
  ClientWidth = 450
  Color = 1973790
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWhite
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsStayOnTop
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 17
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 450
    Height = 46
    Align = alTop
    BevelOuter = bvNone
    Color = 1513239
    ParentBackground = False
    TabOrder = 0
    object lblTitle: TLabel
      Left = 16
      Top = 11
      Width = 286
      Height = 23
      Caption = 'AUTO-CLICK & MAKRO POMOCN'#258#356'K'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 3318527
      Font.Height = -17
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object gbAkce: TGroupBox
    Left = 12
    Top = 56
    Width = 426
    Height = 95
    Caption = ' 1. Co se m'#258#711' opakovat '
    TabOrder = 1
    object rbPravyKlik: TRadioButton
      Left = 16
      Top = 28
      Width = 240
      Height = 20
      Caption = 'Prav'#258#169' tla'#196#356#258#173'tko my'#313#711'i (Otv'#258#173'r'#258#711'n'#258#173' truhel)'
      Checked = True
      TabOrder = 0
      TabStop = True
      OnClick = AkceChanged
    end
    object rbLevyKlik: TRadioButton
      Left = 16
      Top = 58
      Width = 175
      Height = 20
      Caption = 'Lev'#258#169' tla'#196#356#258#173'tko my'#313#711'i'
      TabOrder = 1
      OnClick = AkceChanged
    end
    object rbKlavesa: TRadioButton
      Left = 205
      Top = 58
      Width = 115
      Height = 20
      Caption = 'Kl'#258#711'vesa ve h'#313#8482'e:'
      TabOrder = 2
      OnClick = AkceChanged
    end
    object cbKlavesa: TComboBox
      Left = 325
      Top = 55
      Width = 85
      Height = 25
      Style = csDropDownList
      Enabled = False
      ItemIndex = 0
      TabOrder = 3
      Text = 'F1'
      Items.Strings = (
        'F1'
        'F2'
        'F3'
        'F4'
        '1'
        '2'
        '3'
        '4'
        'Mezern'#258#173'k')
    end
  end
  object gbNastaveni: TGroupBox
    Left = 12
    Top = 160
    Width = 426
    Height = 165
    Caption = ' 2. Prodlevy a limity '
    TabOrder = 2
    object lblInterval: TLabel
      Left = 16
      Top = 30
      Width = 188
      Height = 17
      Caption = 'Prodleva mezi kliknut'#258#173'mi/stisky:'
    end
    object lblMs1: TLabel
      Left = 262
      Top = 30
      Width = 17
      Height = 17
      Caption = 'ms'
    end
    object lblHoldTime: TLabel
      Left = 16
      Top = 64
      Width = 154
      Height = 17
      Caption = 'D'#258#169'lka podr'#313#318'en'#258#173' stisku:'
    end
    object lblMs2: TLabel
      Left = 262
      Top = 64
      Width = 17
      Height = 17
      Caption = 'ms'
    end
    object lblStartDelay: TLabel
      Left = 16
      Top = 98
      Width = 180
      Height = 17
      Caption = 'Prodleva p'#313#8482'ed spu'#313#711't'#196#8250'n'#258#173'm:'
    end
    object lblSec: TLabel
      Left = 262
      Top = 98
      Width = 6
      Height = 17
      Caption = 's'
    end
    object lblPocet: TLabel
      Left = 16
      Top = 132
      Width = 160
      Height = 17
      Caption = 'Max. po'#196#356'et akc'#258#173' (0 = '#226#136#382'):'
    end
    object edtInterval: TEdit
      Left = 196
      Top = 27
      Width = 60
      Height = 25
      Alignment = taCenter
      NumbersOnly = True
      TabOrder = 0
      Text = '120'
    end
    object edtHoldTime: TEdit
      Left = 196
      Top = 61
      Width = 60
      Height = 25
      Alignment = taCenter
      NumbersOnly = True
      TabOrder = 1
      Text = '25'
    end
    object edtStartDelay: TEdit
      Left = 196
      Top = 95
      Width = 60
      Height = 25
      Alignment = taCenter
      NumbersOnly = True
      TabOrder = 2
      Text = '2'
    end
    object edtMaxPocet: TEdit
      Left = 196
      Top = 129
      Width = 60
      Height = 25
      Alignment = taCenter
      NumbersOnly = True
      TabOrder = 3
      Text = '200'
    end
    object chkHumanizer: TCheckBox
      Left = 288
      Top = 30
      Width = 128
      Height = 20
      Caption = 'Odchylka ('#194#177'25 %)'
      Checked = True
      State = cbChecked
      TabOrder = 4
    end
    object btnPreset200: TButton
      Left = 288
      Top = 127
      Width = 124
      Height = 27
      Caption = '1 Stack (200 ks)'
      TabOrder = 5
      OnClick = btnPreset200Click
    end
  end
  object pnlStatus: TPanel
    Left = 12
    Top = 336
    Width = 426
    Height = 76
    BevelOuter = bvLowered
    Color = 1513239
    ParentBackground = False
    TabOrder = 3
    object lblStav: TLabel
      Left = 16
      Top = 12
      Width = 139
      Height = 21
      Caption = 'STAV: ZASTAVENO'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 6711039
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblPocitadlo: TLabel
      Left = 16
      Top = 42
      Width = 147
      Height = 17
      Caption = 'Provedeno akc'#258#173': 0 / 200'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clSilver
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object btnToggle: TButton
      Left = 245
      Top = 14
      Width = 165
      Height = 48
      Caption = 'START (F9)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -14
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnToggleClick
    end
  end
  object TimerMakro: TTimer
    Enabled = False
    Interval = 120
    OnTimer = TimerMakroTimer
    Left = 392
    Top = 8
  end
end
