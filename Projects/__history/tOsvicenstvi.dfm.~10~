object OsvForm: TOsvForm
  Left = 0
  Top = 0
  Caption = 'Osv'#237'censtv'#237
  ClientHeight = 249
  ClientWidth = 290
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnResize = FormResize
  OnShow = FormShow
  DesignSize = (
    290
    249)
  TextHeight = 15
  object btnRefresh: TStyledSpeedButton
    Left = 231
    Top = 8
    Width = 55
    Height = 41
    Caption = 'Obnovit'
    OnClick = btnRefreshClick
  end
  object btnOpenGitHub: TStyledSpeedButton
    Left = 88
    Top = 39
    Width = 65
    Height = 22
    Caption = 'btnOpenGitHub'
    Visible = False
    OnClick = btnOpenGitHubClick
  end
  object lblInfo: TLabel
    Left = 8
    Top = 55
    Width = 274
    Height = 25
    Anchors = [akLeft, akTop, akRight]
    AutoSize = False
    Caption = 'lblInfo'
    WordWrap = True
    ExplicitWidth = 271
  end
  object btnScan: TStyledSpeedButton
    Left = 26
    Top = 86
    Width = 226
    Height = 27
    Hint = 'Vybrat oblast obrazovky a vyhledat text'
    Anchors = [akLeft, akTop, akRight]
    Caption = 'Skenovat'
    ParentShowHint = False
    ShowHint = True
    OnClick = btnScanClick
  end
  object sbSearch: TSearchBox
    Left = 8
    Top = 8
    Width = 217
    Height = 25
    Anchors = [akLeft, akTop, akRight]
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentFont = False
    ParentShowHint = False
    ShowHint = False
    TabOrder = 0
    TextHint = 'Sem zadej n'#225'pov'#283'du na lokaci'
    OnChange = sbSearchChange
    OnKeyDown = sbSearchKeyDown
    OnInvokeSearch = sbSearchInvokeSearch
  end
  object reOdpoved: TRichEdit
    Left = 26
    Top = 114
    Width = 226
    Height = 91
    Anchors = [akLeft, akTop, akRight, akBottom]
    Font.Charset = EASTEUROPE_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = 'Segoe UI'
    Font.Style = []
    Lines.Strings = (
      'reOdpoved')
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 1
    ExplicitWidth = 223
  end
  object tsStayOnTop: TToggleSwitch
    Left = 8
    Top = 221
    Width = 73
    Height = 20
    Anchors = [akLeft, akBottom]
    TabOrder = 2
    OnClick = tsStayOnTopClick
    ExplicitTop = 197
  end
  object btnCopy: TStyledButton
    Left = 211
    Top = 216
    Width = 75
    Height = 25
    Anchors = [akRight, akBottom]
    Caption = 'Kop'#237'rovat'
    TabOrder = 3
    Visible = False
    OnClick = btnCopyClick
  end
  object tmrDebounce: TTimer
    Enabled = False
    Interval = 120
    OnTimer = tmrDebounceTimer
    Left = 128
    Top = 216
  end
end
