object frmBonusy: TfrmBonusy
  Left = 0
  Top = 0
  Caption = 'tBonusy - doporu'#196#356'en'#258#173' bonus'#313#379
  ClientHeight = 610
  ClientWidth = 1050
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 13
  object lblNadpis: TLabel
    Left = 20
    Top = 16
    Width = 300
    Height = 23
    Caption = 'P'#313#8482'ehled bonus'#313#379' podle levelu'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -19
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblLevel: TLabel
    Left = 20
    Top = 62
    Width = 29
    Height = 13
    Caption = 'Level:'
  end
  object lblZamereni: TLabel
    Left = 220
    Top = 62
    Width = 73
    Height = 13
    Caption = 'Zam'#196#8250#313#8482'en'#258#173':'
  end
  object lblPopis: TLabel
    Left = 20
    Top = 110
    Width = 1010
    Height = 34
    AutoSize = False
    Caption = 'Vyber level a zam'#196#8250#313#8482'en'#258#173'.'
    WordWrap = True
  end
  object lblPoznamka: TLabel
    Left = 20
    Top = 537
    Width = 1010
    Height = 55
    AutoSize = False
    Caption = 'Pozn'#258#711'mka k doporu'#196#356'en'#258#173
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsItalic]
    ParentFont = False
    WordWrap = True
  end
  object cmbLevel: TComboBox
    Left = 65
    Top = 57
    Width = 125
    Height = 21
    Style = csDropDownList
    TabOrder = 0
    OnChange = FiltrChange
  end
  object cmbZamereni: TComboBox
    Left = 282
    Top = 57
    Width = 125
    Height = 21
    Style = csDropDownList
    TabOrder = 1
    OnChange = FiltrChange
  end
  object lvDoporuceni: TListView
    Left = 20
    Top = 158
    Width = 1010
    Height = 365
    Columns = <
      item
        Caption = 'Slot v'#258#733'bavy'
        Width = 145
      end
      item
        Caption = '1. priorita'
        Width = 180
      end
      item
        Caption = '2. priorita'
        Width = 180
      end
      item
        Caption = '3. priorita'
        Width = 180
      end
      item
        Caption = 'Pozn'#258#711'mka'
        Width = 300
      end>
    ReadOnly = True
    RowSelect = True
    TabOrder = 2
    ViewStyle = vsReport
  end
end
