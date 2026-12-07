unit tBug;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ActiveX,
  System.SysUtils, System.Classes, System.Variants, System.IOUtils, System.UITypes,
  System.JSON, System.Net.Mime, System.Net.HttpClient, System.Net.HttpClientComponent, System.Win.ComObj, System.Win.Registry,
  Vcl.Graphics, Vcl.Imaging.pngimage, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TFormBug = class(TForm)
    lblUpozorneni: TLabel;
    lblPopis: TLabel;
    memPopis: TMemo;
    chkSouhlas: TCheckBox;
    btnOdeslat: TButton;
    btnZavrit: TButton;
    procedure btnOdeslatClick(Sender: TObject);
  private
    FScreenshotPath: string;
    function GetErrorLogPath: string;
    function GetSystemInfo: string;
    function GetApplicationVersion: string;
    function GetRunningApplicationInfo: string;
    function GetCpuInfo: string;
    function GetGpuInfo: string;
    function GetMemoryInfo: string;
    function GetComputerInfo: string;
    function GetBoardInfo: string;
    function GetBiosInfo: string;
    procedure CaptureScreenshot(const AFileName: string);
    procedure AppendExceptionToLog(E: Exception);
  public
    procedure OpenBugReport;
    procedure HandleApplicationException(Sender: TObject; E: Exception);
  end;

var
  FormBug: TFormBug;

implementation

{$R *.dfm}

const
  CAppVersion = '3.2.1.2';
  CWebhookEnvironmentVariable = 'TRITON_DISCORD_WEBHOOK';
  CMaxDescriptionLength = 900;
  CMaxEmbedFieldLength = 500;
  CTH32CS_SNAPTHREAD = $00000004;

type
  TMemoryStatusExLocal = packed record
    dwLength: DWORD;
    dwMemoryLoad: DWORD;
    ullTotalPhys: UInt64;
    ullAvailPhys: UInt64;
    ullTotalPageFile: UInt64;
    ullAvailPageFile: UInt64;
    ullTotalVirtual: UInt64;
    ullAvailVirtual: UInt64;
    ullAvailExtendedVirtual: UInt64;
  end;

  TProcessMemoryCountersLocal = record
    cb: DWORD;
    PageFaultCount: DWORD;
    PeakWorkingSetSize: NativeUInt;
    WorkingSetSize: NativeUInt;
    QuotaPeakPagedPoolUsage: NativeUInt;
    QuotaPagedPoolUsage: NativeUInt;
    QuotaPeakNonPagedPoolUsage: NativeUInt;
    QuotaNonPagedPoolUsage: NativeUInt;
    PagefileUsage: NativeUInt;
    PeakPagefileUsage: NativeUInt;
  end;

  TThreadEntry32Local = record
    dwSize: DWORD;
    cntUsage: DWORD;
    th32ThreadID: DWORD;
    th32OwnerProcessID: DWORD;
    tpBasePri: LongInt;
    tpDeltaPri: LongInt;
    dwFlags: DWORD;
  end;

  TDisplayDeviceInfo = packed record
    cb: DWORD;
    DeviceName: array[0..31] of WideChar;
    DeviceString: array[0..127] of WideChar;
    StateFlags: DWORD;
    DeviceID: array[0..127] of WideChar;
    DeviceKey: array[0..127] of WideChar;
  end;

function GlobalMemoryStatusExLocal(var AStatus: TMemoryStatusExLocal): BOOL;
  stdcall; external 'kernel32.dll' name 'GlobalMemoryStatusEx';
function EnumDisplayDevicesWLocal(ADevice: PWideChar; ADeviceNumber: DWORD;
  ADisplayDevice: Pointer; AFlags: DWORD): BOOL;
  stdcall; external 'user32.dll' name 'EnumDisplayDevicesW';
function GetProcessMemoryInfoLocal(AProcess: THandle;
  var ACounters: TProcessMemoryCountersLocal; ASize: DWORD): BOOL;
  stdcall; external 'psapi.dll' name 'GetProcessMemoryInfo';
function CreateToolhelp32SnapshotLocal(AFlags, AProcessID: DWORD): THandle;
  stdcall; external 'kernel32.dll' name 'CreateToolhelp32Snapshot';
function Thread32FirstLocal(ASnapshot: THandle;
  var AEntry: TThreadEntry32Local): BOOL;
  stdcall; external 'kernel32.dll' name 'Thread32First';
function Thread32NextLocal(ASnapshot: THandle;
  var AEntry: TThreadEntry32Local): BOOL;
  stdcall; external 'kernel32.dll' name 'Thread32Next';

function FileTimeToUInt64Local(const AFileTime: TFileTime): UInt64;
begin
  Result := (UInt64(AFileTime.dwHighDateTime) shl 32) or
    UInt64(AFileTime.dwLowDateTime);
end;

function GetCurrentProcessThreadCount: Integer;
var
  Snapshot: THandle;
  Entry: TThreadEntry32Local;
  CurrentProcessID: DWORD;
begin
  Result := -1;
  Snapshot := CreateToolhelp32SnapshotLocal(CTH32CS_SNAPTHREAD, 0);
  if Snapshot = INVALID_HANDLE_VALUE then
    Exit;
  try
    Entry.dwSize := SizeOf(Entry);
    if Thread32FirstLocal(Snapshot, Entry) then
    begin
      Result := 0;
      CurrentProcessID := GetCurrentProcessId;
      repeat
        if Entry.th32OwnerProcessID = CurrentProcessID then
          Inc(Result);
      until not Thread32NextLocal(Snapshot, Entry);
    end;
  finally
    CloseHandle(Snapshot);
  end;
end;

function ReadRegistryValue(const AKey, AValueName: string): string;
var
  Registry: TRegistry;
begin
  Result := '';
  Registry := TRegistry.Create(KEY_READ);
  try
    Registry.RootKey := HKEY_LOCAL_MACHINE;
    if Registry.OpenKeyReadOnly(AKey) and Registry.ValueExists(AValueName) then
    begin
      case Registry.GetDataType(AValueName) of
        rdString, rdExpandString: Result := Trim(Registry.ReadString(AValueName));
        rdInteger: Result := IntToStr(Registry.ReadInteger(AValueName));
      end;
    end;
  except
    Result := '';
  end;
  Registry.Free;
end;

function GetGpuRegistryInfo: string;
var
  Registry: TRegistry;
  AdapterKeys, DeviceKeys: TStringList;
  I, J: Integer;
  KeyPath, AdapterName, DriverVersion: string;
begin
  Result := '';
  Registry := TRegistry.Create(KEY_READ);
  AdapterKeys := TStringList.Create;
  DeviceKeys := TStringList.Create;
  try
    Registry.RootKey := HKEY_LOCAL_MACHINE;
    if not Registry.OpenKeyReadOnly('SYSTEM\CurrentControlSet\Control\Video') then
      Exit;
    Registry.GetKeyNames(AdapterKeys);
    Registry.CloseKey;

    for I := 0 to AdapterKeys.Count - 1 do
    begin
      KeyPath := 'SYSTEM\CurrentControlSet\Control\Video\' + AdapterKeys[I];
      Registry.CloseKey;
      if not Registry.OpenKeyReadOnly(KeyPath) then
        Continue;
      DeviceKeys.Clear;
      Registry.GetKeyNames(DeviceKeys);
      Registry.CloseKey;

      for J := 0 to DeviceKeys.Count - 1 do
      begin
        Registry.CloseKey;
        if not Registry.OpenKeyReadOnly(KeyPath + '\' + DeviceKeys[J]) then
          Continue;
        AdapterName := '';
        DriverVersion := '';
        if Registry.ValueExists('DriverDesc') then
          AdapterName := Trim(Registry.ReadString('DriverDesc'));
        if (AdapterName = '') and
           Registry.ValueExists('HardwareInformation.AdapterString') then
          AdapterName := Trim(Registry.ReadString('HardwareInformation.AdapterString'));
        if Registry.ValueExists('DriverVersion') then
          DriverVersion := Trim(Registry.ReadString('DriverVersion'));

        if AdapterName <> '' then
        begin
          if Result <> '' then
            Result := Result + sLineBreak;
          Result := Result + 'Grafický adaptér: ' + AdapterName;
          if DriverVersion <> '' then
            Result := Result + '; verze ovladače: ' + DriverVersion;
        end;
      end;
    end;
  finally
    Registry.CloseKey;
    Registry.Free;
    DeviceKeys.Free;
    AdapterKeys.Free;
  end;
end;

function WMIPropertyLabel(const AProperty: string): string;
begin
  if SameText(AProperty, 'Name') then Result := 'Název'
  else if SameText(AProperty, 'Manufacturer') then Result := 'Výrobce'
  else if SameText(AProperty, 'NumberOfCores') then Result := 'Fyzická jádra'
  else if SameText(AProperty, 'NumberOfLogicalProcessors') then Result := 'Logická vlákna'
  else if SameText(AProperty, 'MaxClockSpeed') then Result := 'Maximální takt (MHz)'
  else if SameText(AProperty, 'DriverVersion') then Result := 'Verze ovladače'
  else if SameText(AProperty, 'AdapterRAM') then Result := 'VRAM dle WMI'
  else if SameText(AProperty, 'Capacity') then Result := 'Kapacita modulu'
  else if SameText(AProperty, 'TotalPhysicalMemory') then Result := 'Celková fyzická paměť'
  else if SameText(AProperty, 'Speed') then Result := 'Rychlost (MHz)'
  else if SameText(AProperty, 'Model') then Result := 'Model'
  else if SameText(AProperty, 'SystemType') then Result := 'Typ systému'
  else if SameText(AProperty, 'Product') then Result := 'Produkt'
  else if SameText(AProperty, 'Version') then Result := 'Verze'
  else if SameText(AProperty, 'SMBIOSBIOSVersion') then Result := 'Verze BIOSu'
  else Result := AProperty;
end;

function QueryWMI(const AQuery: string; const AProperties: array of string): string;
var
  InitResult: HResult;
  NeedUninitialize: Boolean;
  Locator, Services, Items, Item, PropValue: OleVariant;
  Enumerator: IEnumVariant;
  Fetched: LongWord;
  I: Integer;
  Value, Row: string;
  ByteCount: UInt64;
begin
  Result := '';
  InitResult := CoInitialize(nil);
  NeedUninitialize := (InitResult = S_OK) or (InitResult = S_FALSE);
  if (InitResult <> S_OK) and (InitResult <> S_FALSE) and
     (InitResult <> RPC_E_CHANGED_MODE) then
  begin
    Result := 'Nedostupné (WMI)';
    Exit;
  end;

  try
    try
      Locator := CreateOleObject('WbemScripting.SWbemLocator');
      Services := Locator.ConnectServer('.', 'root\CIMV2');
      Services.Security_.ImpersonationLevel := 3;
      Items := Services.ExecQuery(AQuery, 'WQL', 48);
      Enumerator := IUnknown(Items._NewEnum) as IEnumVariant;

      while Enumerator.Next(1, Item, Fetched) = S_OK do
      begin
        if Fetched = 0 then
          Break;
        Row := '';
        for I := Low(AProperties) to High(AProperties) do
        begin
          Value := '';
          try
            PropValue := Item.Properties_.Item(AProperties[I]).Value;
            if not VarIsNull(PropValue) and not VarIsEmpty(PropValue) then
              Value := Trim(VarToStr(PropValue));
          except
            Value := '';
          end;

          if Value <> '' then
          begin
            if SameText(AProperties[I], 'AdapterRAM') or
               SameText(AProperties[I], 'Capacity') or
               SameText(AProperties[I], 'TotalPhysicalMemory') then
            begin
              if TryStrToUInt64(Value, ByteCount) then
                Value := FormatFloat('0.0', ByteCount / 1073741824) + ' GB';
            end;

            if Row <> '' then
              Row := Row + '; ';
            Row := Row + WMIPropertyLabel(AProperties[I]) + ': ' + Value;
          end;
        end;

        if Row <> '' then
        begin
          if Result <> '' then
            Result := Result + sLineBreak;
          Result := Result + Row;
        end;
        VarClear(Item);
        VarClear(PropValue);
      end;
    except
      on E: Exception do
        if Result = '' then
          Result := 'Nedostupné (WMI)';
    end;
  finally
    Enumerator := nil;
    VarClear(PropValue);
    VarClear(Item);
    VarClear(Items);
    VarClear(Services);
    VarClear(Locator);
    if NeedUninitialize then
      CoUninitialize;
  end;

  if Result = '' then
    Result := 'Nezjištěno';
end;

function NewEmbedField(const AName, AValue: string): TJSONObject;
var
  SafeValue: string;
begin
  SafeValue := AValue;
  if SafeValue = '' then
    SafeValue := 'Nezjištěno';
  if Length(SafeValue) > CMaxEmbedFieldLength then
    SafeValue := Copy(SafeValue, 1, CMaxEmbedFieldLength - 18) + sLineBreak +
      '[výpis zkrácen]';
  Result := TJSONObject.Create;
  Result.AddPair('name', AName);
  Result.AddPair('value', SafeValue);
end;

function TFormBug.GetErrorLogPath: string;
var
  BasePath: string;
begin
  BasePath := GetEnvironmentVariable('LOCALAPPDATA');
  if BasePath = '' then
    BasePath := TPath.GetDocumentsPath;
  BasePath := TPath.Combine(BasePath, 'TRITON Lobby');
  TDirectory.CreateDirectory(BasePath);
  Result := TPath.Combine(BasePath, 'error.log');
end;

function TFormBug.GetApplicationVersion: string;
begin
  // Synchronizovat s verzí aplikace v Lobby.dproj a konstantou updateru.
  Result := CAppVersion;
end;

function TFormBug.GetRunningApplicationInfo: string;
var
  Counters: TProcessMemoryCountersLocal;
  CreationTime, ExitTime, KernelTime, UserTime, CurrentTime: TFileTime;
  StartTimeValue, CurrentTimeValue, RunningSeconds: UInt64;
  ThreadCount: Integer;
begin
  Result := Format('Proces: %s; PID: %d',
    [ExtractFileName(ParamStr(0)), Integer(GetCurrentProcessId)]);

  if GetProcessTimes(GetCurrentProcess, CreationTime, ExitTime, KernelTime,
    UserTime) then
  begin
    GetSystemTimeAsFileTime(CurrentTime);
    StartTimeValue := FileTimeToUInt64Local(CreationTime);
    CurrentTimeValue := FileTimeToUInt64Local(CurrentTime);
    if CurrentTimeValue >= StartTimeValue then
    begin
      RunningSeconds := (CurrentTimeValue - StartTimeValue) div 10000000;
      Result := Result + Format('; doba běhu: %d d %d h %d min',
        [Int64(RunningSeconds div 86400),
         Integer((RunningSeconds div 3600) mod 24),
         Integer((RunningSeconds div 60) mod 60)]);
    end;
  end;

  FillChar(Counters, SizeOf(Counters), 0);
  Counters.cb := SizeOf(Counters);
  if GetProcessMemoryInfoLocal(GetCurrentProcess, Counters, SizeOf(Counters)) then
    Result := Result + '; pracovní paměť: ' +
      FormatFloat('0.0', Counters.WorkingSetSize / 1048576.0) + ' MB'
  else
    Result := Result + '; pracovní paměť: nezjištěna';

  ThreadCount := GetCurrentProcessThreadCount;
  if ThreadCount >= 0 then
    Result := Result + '; vlákna: ' + IntToStr(ThreadCount)
  else
    Result := Result + '; vlákna: nezjištěna';
end;

function TFormBug.GetSystemInfo: string;
var
  SI: TSystemInfo;
  Architecture: string;
begin
  GetNativeSystemInfo(SI);
  case SI.wProcessorArchitecture of
    0: Architecture := 'x86';
    5: Architecture := 'ARM';
    6: Architecture := 'Itanium';
    9: Architecture := 'x64';
    12: Architecture := 'ARM64';
  else
    Architecture := 'neznámá';
  end;

  Result := Format('Windows %d.%d (build %d); architektura %s; aplikace %d-bit; logické procesory %d',
    [TOSVersion.Major, TOSVersion.Minor, TOSVersion.Build, Architecture,
     SizeOf(Pointer) * 8, SI.dwNumberOfProcessors]);
end;

function TFormBug.GetCpuInfo: string;
var
  WMIResult, ProcessorName, Vendor, Speed: string;
  SI: TSystemInfo;
begin
  WMIResult := QueryWMI(
    'SELECT Name, Manufacturer, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed FROM Win32_Processor',
    ['Name', 'Manufacturer', 'NumberOfCores', 'NumberOfLogicalProcessors', 'MaxClockSpeed']);
  if (WMIResult <> 'Nedostupné (WMI)') and (WMIResult <> 'Nezjištěno') then
  begin
    Result := WMIResult;
    Exit;
  end;

  ProcessorName := ReadRegistryValue(
    'HARDWARE\DESCRIPTION\System\CentralProcessor\0', 'ProcessorNameString');
  Vendor := ReadRegistryValue(
    'HARDWARE\DESCRIPTION\System\CentralProcessor\0', 'VendorIdentifier');
  Speed := ReadRegistryValue(
    'HARDWARE\DESCRIPTION\System\CentralProcessor\0', '~MHz');
  Result := '';
  if ProcessorName <> '' then
    Result := 'Název: ' + ProcessorName;
  if Vendor <> '' then
  begin
    if Result <> '' then Result := Result + '; ';
    Result := Result + 'Výrobce: ' + Vendor;
  end;
  if Speed <> '' then
  begin
    if Result <> '' then Result := Result + '; ';
    Result := Result + 'Takt: ' + Speed + ' MHz';
  end;
  GetNativeSystemInfo(SI);
  if Result <> '' then Result := Result + '; ';
  Result := Result + Format('Logická vlákna: %d', [SI.dwNumberOfProcessors]);
end;

function TFormBug.GetGpuInfo: string;
var
  Device: TDisplayDeviceInfo;
  DeviceNumber: DWORD;
  DeviceText, RegistryInfo: string;
begin
  Result := QueryWMI(
    'SELECT Name, DriverVersion, AdapterRAM FROM Win32_VideoController',
    ['Name', 'DriverVersion', 'AdapterRAM']);
  if (Result <> 'Nedostupné (WMI)') and (Result <> 'Nezjištěno') then
    Exit;

  Result := '';
  DeviceNumber := 0;
  while DeviceNumber < 32 do
  begin
    FillChar(Device, SizeOf(Device), 0);
    Device.cb := SizeOf(Device);
    if not EnumDisplayDevicesWLocal(nil, DeviceNumber, @Device, 0) then
      Break;
    if (Device.StateFlags and $00000008) = 0 then
    begin
      DeviceText := Trim(string(PWideChar(@Device.DeviceString[0])));
      if DeviceText <> '' then
      begin
        if Result <> '' then
          Result := Result + sLineBreak;
        Result := Result + 'Grafický adaptér: ' + DeviceText;
      end;
    end;
    Inc(DeviceNumber);
  end;
  if Result = '' then
  begin
    try
      RegistryInfo := GetGpuRegistryInfo;
    except
      RegistryInfo := '';
    end;
    if RegistryInfo <> '' then
      Result := RegistryInfo
    else
      Result := 'Model grafického adaptéru není dostupný';
  end;
end;

function TFormBug.GetMemoryInfo: string;
var
  MemoryStatus: TMemoryStatusExLocal;
  ModuleInfo: string;
begin
  FillChar(MemoryStatus, SizeOf(MemoryStatus), 0);
  MemoryStatus.dwLength := SizeOf(MemoryStatus);
  if GlobalMemoryStatusExLocal(MemoryStatus) then
    Result := Format('Fyzická RAM: %s GB celkem; %s GB dostupné',
      [FormatFloat('0.0', MemoryStatus.ullTotalPhys / 1073741824),
       FormatFloat('0.0', MemoryStatus.ullAvailPhys / 1073741824)])
  else
    Result := QueryWMI('SELECT TotalPhysicalMemory FROM Win32_ComputerSystem',
      ['TotalPhysicalMemory']);

  ModuleInfo := QueryWMI(
    'SELECT Capacity, Speed, Manufacturer FROM Win32_PhysicalMemory',
    ['Capacity', 'Speed', 'Manufacturer']);
  if (ModuleInfo <> 'Nedostupné (WMI)') and (ModuleInfo <> 'Nezjištěno') then
    Result := Result + sLineBreak + 'Paměťové moduly: ' + ModuleInfo;
end;

function TFormBug.GetComputerInfo: string;
var
  WMIResult, Manufacturer, Model: string;
begin
  WMIResult := QueryWMI(
    'SELECT Manufacturer, Model, SystemType FROM Win32_ComputerSystem',
    ['Manufacturer', 'Model', 'SystemType']);
  if (WMIResult <> 'Nedostupné (WMI)') and (WMIResult <> 'Nezjištěno') then
  begin
    Result := WMIResult;
    Exit;
  end;
  Manufacturer := ReadRegistryValue('HARDWARE\DESCRIPTION\System\BIOS',
    'SystemManufacturer');
  Model := ReadRegistryValue('HARDWARE\DESCRIPTION\System\BIOS',
    'SystemProductName');
  Result := '';
  if Manufacturer <> '' then Result := 'Výrobce: ' + Manufacturer;
  if Model <> '' then
  begin
    if Result <> '' then Result := Result + '; ';
    Result := Result + 'Model: ' + Model;
  end;
  if Result = '' then Result := 'Údaje o modelu počítače nejsou dostupné';
end;

function TFormBug.GetBoardInfo: string;
var
  WMIResult, Manufacturer, Product, Version: string;
begin
  WMIResult := QueryWMI('SELECT Manufacturer, Product, Version FROM Win32_BaseBoard',
    ['Manufacturer', 'Product', 'Version']);
  if (WMIResult <> 'Nedostupné (WMI)') and (WMIResult <> 'Nezjištěno') then
  begin
    Result := WMIResult;
    Exit;
  end;
  Manufacturer := ReadRegistryValue('HARDWARE\DESCRIPTION\System\BIOS',
    'BaseBoardManufacturer');
  Product := ReadRegistryValue('HARDWARE\DESCRIPTION\System\BIOS',
    'BaseBoardProduct');
  Version := ReadRegistryValue('HARDWARE\DESCRIPTION\System\BIOS',
    'BaseBoardVersion');
  Result := '';
  if Manufacturer <> '' then Result := 'Výrobce: ' + Manufacturer;
  if Product <> '' then
  begin
    if Result <> '' then Result := Result + '; ';
    Result := Result + 'Produkt: ' + Product;
  end;
  if Version <> '' then
  begin
    if Result <> '' then Result := Result + '; ';
    Result := Result + 'Verze: ' + Version;
  end;
  if Result = '' then Result := 'Údaje o základní desce nejsou dostupné';
end;

function TFormBug.GetBiosInfo: string;
var
  WMIResult, Manufacturer, Version: string;
begin
  WMIResult := QueryWMI('SELECT Manufacturer, SMBIOSBIOSVersion FROM Win32_BIOS',
    ['Manufacturer', 'SMBIOSBIOSVersion']);
  if (WMIResult <> 'Nedostupné (WMI)') and (WMIResult <> 'Nezjištěno') then
  begin
    Result := WMIResult;
    Exit;
  end;
  Manufacturer := ReadRegistryValue('HARDWARE\DESCRIPTION\System\BIOS',
    'BIOSVendor');
  Version := ReadRegistryValue('HARDWARE\DESCRIPTION\System\BIOS',
    'BIOSVersion');
  Result := '';
  if Manufacturer <> '' then Result := 'Výrobce: ' + Manufacturer;
  if Version <> '' then
  begin
    if Result <> '' then Result := Result + '; ';
    Result := Result + 'Verze: ' + Version;
  end;
  if Result = '' then Result := 'Údaje o BIOSu nejsou dostupné';
end;

procedure TFormBug.CaptureScreenshot(const AFileName: string);
var
  Bitmap: TBitmap;
  PNG: TPNGImage;
  ScreenDC: HDC;
  X, Y, W, H: Integer;
  Captured: Boolean;
begin
  X := GetSystemMetrics(SM_XVIRTUALSCREEN);
  Y := GetSystemMetrics(SM_YVIRTUALSCREEN);
  W := GetSystemMetrics(SM_CXVIRTUALSCREEN);
  H := GetSystemMetrics(SM_CYVIRTUALSCREEN);
  if (W <= 0) or (H <= 0) then
    raise Exception.Create('Nepodařilo se zjistit rozměry obrazovky.');

  Bitmap := TBitmap.Create;
  try
    Bitmap.PixelFormat := pf24bit;
    Bitmap.SetSize(W, H);
    ScreenDC := GetDC(0);
    if ScreenDC = 0 then
      raise Exception.Create('Nepodařilo se získat obrazovku pro snímek.');
    try
      Captured := BitBlt(Bitmap.Canvas.Handle, 0, 0, W, H, ScreenDC, X, Y,
        SRCCOPY or $40000000);
    finally
      ReleaseDC(0, ScreenDC);
    end;
    if not Captured then
      RaiseLastOSError;

    PNG := TPNGImage.Create;
    try
      PNG.Assign(Bitmap);
      PNG.SaveToFile(AFileName);
    finally
      PNG.Free;
    end;
  finally
    Bitmap.Free;
  end;
end;

procedure TFormBug.AppendExceptionToLog(E: Exception);
var
  LogPath, Entry: string;
begin
  LogPath := GetErrorLogPath;
  Entry := Format('[%s] %s: %s%s',
    [FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', Now), E.ClassName, E.Message,
     sLineBreak + sLineBreak]);
  TFile.AppendAllText(LogPath, Entry, TEncoding.UTF8);
end;

procedure TFormBug.HandleApplicationException(Sender: TObject; E: Exception);
begin
  try
    AppendExceptionToLog(E);
  except
    on LogError: Exception do
      OutputDebugString(PChar('TRITON Lobby: zapis error.log selhal: ' + LogError.Message));
  end;

  MessageDlg('Došlo k neošetřené chybě.' + sLineBreak + E.Message + sLineBreak +
    sLineBreak + 'Záznam byl uložen do:' + sLineBreak + GetErrorLogPath,
    mtError, [mbOK], 0);
end;

procedure TFormBug.OpenBugReport;
begin
  memPopis.Clear;
  chkSouhlas.Checked := False;
  ShowModal;
end;

procedure TFormBug.btnOdeslatClick(Sender: TObject);
var
  WebhookURL, LogPath, Description: string;
  ScreenX, ScreenY: Integer;
  Multipart: TMultipartFormData;
  HTTP: TNetHTTPClient;
  Response: IHTTPResponse;
  Payload, Embed, AllowedMentions: TJSONObject;
  Embeds, Fields: TJSONArray;
begin
  if not chkSouhlas.Checked then
  begin
    MessageDlg('Před odesláním potvrďte, že souhlasíte s odesláním screenshotu a systémových údajů.',
      mtInformation, [mbOK], 0);
    Exit;
  end;

  Description := Trim(memPopis.Text);
  if Description = '' then
  begin
    MessageDlg('Nejprve prosím stručně popište problém.', mtInformation, [mbOK], 0);
    memPopis.SetFocus;
    Exit;
  end;
  Description := Copy(Description, 1, CMaxDescriptionLength);

  WebhookURL := Trim(GetEnvironmentVariable(CWebhookEnvironmentVariable));
  if not (WebhookURL.StartsWith('https://discord.com/api/webhooks/', True) or
          WebhookURL.StartsWith('https://discordapp.com/api/webhooks/', True)) then
  begin
    MessageDlg('Discord webhook není nastavený nebo nemá platný formát.' + sLineBreak +
      'Nastavte proměnnou prostředí TRITON_DISCORD_WEBHOOK a aplikaci znovu spusťte.',
      mtError, [mbOK], 0);
    Exit;
  end;

  btnOdeslat.Enabled := False;
  btnZavrit.Enabled := False;
  FScreenshotPath := TPath.Combine(TPath.GetTempPath,
    'TRITON_bug_' + IntToStr(Int64(GetTickCount64)) + '.png');
  try
    try
    // Dialog se během snímání skryje, aby screenshot zachytil obrazovku,
    // nikoli samotný formulář hlášení.
    Hide;
    Application.ProcessMessages;
    Sleep(200);
    try
      ScreenX := GetSystemMetrics(SM_CXVIRTUALSCREEN);
      ScreenY := GetSystemMetrics(SM_CYVIRTUALSCREEN);
      if (ScreenX <= 0) or (ScreenY <= 0) then
        raise Exception.Create('Nepodařilo se zjistit rozměry obrazovky.');
      CaptureScreenshot(FScreenshotPath);
    finally
      Show;
      BringToFront;
    end;

    // Report se skládá pouze do HTTP payloadu; v aplikaci se nevypisuje náhled.
    Payload := TJSONObject.Create;
    try
      Payload.AddPair('content', 'Nové hlášení chyby z TRITON Lobby');
      Embeds := TJSONArray.Create;
      Embed := TJSONObject.Create;
      Embed.AddPair('title', 'TRITON Lobby - bug report');
      Embed.AddPair('description', Description);

      Fields := TJSONArray.Create;
      Fields.AddElement(NewEmbedField('Verze aplikace', GetApplicationVersion));
      Fields.AddElement(NewEmbedField('Běžící aplikace', GetRunningApplicationInfo));
      Fields.AddElement(NewEmbedField('Systém', GetSystemInfo));
      Fields.AddElement(NewEmbedField('Procesor (CPU)', GetCpuInfo));
      Fields.AddElement(NewEmbedField('Grafika (GPU)', GetGpuInfo));
      Fields.AddElement(NewEmbedField('Paměť (RAM)', GetMemoryInfo));
      Fields.AddElement(NewEmbedField('Model počítače', GetComputerInfo));
      Fields.AddElement(NewEmbedField('Základní deska', GetBoardInfo));
      Fields.AddElement(NewEmbedField('BIOS', GetBiosInfo));
      Embed.AddPair('fields', Fields);
      Embeds.AddElement(Embed);
      Payload.AddPair('embeds', Embeds);

      AllowedMentions := TJSONObject.Create;
      AllowedMentions.AddPair('parse', TJSONArray.Create);
      Payload.AddPair('allowed_mentions', AllowedMentions);

      Multipart := TMultipartFormData.Create;
      try
        Multipart.AddField('payload_json', Payload.ToJSON);
        Multipart.AddFile('files[0]', FScreenshotPath, 'image/png');
        LogPath := GetErrorLogPath;
        if FileExists(LogPath) then
          Multipart.AddFile('files[1]', LogPath, 'text/plain');

        HTTP := TNetHTTPClient.Create(nil);
        try
          HTTP.HandleRedirects := True;
          HTTP.ConnectionTimeout := 10000;
          HTTP.ResponseTimeout := 30000;
          HTTP.UserAgent := 'TRITON-Lobby-BugReporter/1.0';
          Response := HTTP.Post(WebhookURL, Multipart);
          if (Response = nil) or (Response.StatusCode < 200) or
             (Response.StatusCode >= 300) then
          begin
            if Response <> nil then
              raise Exception.CreateFmt('Discord vrátil HTTP %d: %s',
                [Response.StatusCode, Response.ContentAsString(TEncoding.UTF8)])
            else
              raise Exception.Create('Discord nevrátil odpověď.');
          end;
        finally
          HTTP.Free;
        end;
      finally
        Multipart.Free;
      end;
    finally
      Payload.Free;
    end;

    MessageDlg('Děkujeme, hlášení bylo odesláno.', mtInformation, [mbOK], 0);
    ModalResult := mrOk;
  except
    on E: Exception do
      MessageDlg('Hlášení se nepodařilo odeslat:' + sLineBreak + E.Message,
        mtError, [mbOK], 0);
    end;
  finally
    btnOdeslat.Enabled := True;
    btnZavrit.Enabled := True;
    if (FScreenshotPath <> '') and FileExists(FScreenshotPath) then
      TFile.Delete(FScreenshotPath);
    FScreenshotPath := '';
  end;
end;

end.
