; Inno Setup skript pre "Moje recepty"
; Kompiluje sa na Windows: Inno Setup Compiler -> Open -> recepty.iss -> Build -> Compile
; Pred kompiláciou musí existovať build:  flutter build windows --release

#define MyAppName "Moje recepty"
#define MyAppVersion "1.2.0"
#define MyAppPublisher "Theemis"
#define MyAppExeName "recepty.exe"
#define MyBuildDir "build\windows\x64\runner\Release"

[Setup]
; POZOR: AppId sa nikdy nemení. Podľa neho inštalátor spozná predchádzajúcu
; verziu a urobí z nej aktualizáciu namiesto druhej súbežnej inštalácie.
AppId={{EAB64886-8D3E-4AA7-9016-5D871924DB3D}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
OutputDir=dist
OutputBaseFilename=moje-recepty-{#MyAppVersion}-setup
SetupIconFile=windows\runner\resources\app_icon.ico
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

; Inštalácia bez práv správcu (do %LOCALAPPDATA%\Programs).
; Ak si používateľ vyberie priečinok, kam bežný používateľ nesmie zapisovať
; (napr. Program Files), Inno si vypýta práva správcu cez dialóg.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

; Umožní inštaláciu do už existujúceho priečinka bez zbytočnej otázky –
; typicky tam, kde má používateľ rozbalený starý ZIP.
DirExistsWarning=no

; Ak je aplikácia spustená, inštalátor ponúkne jej zatvorenie a pokračuje.
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "sk"; MessagesFile: "compiler:Languages\Slovak.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

; Pred kopírovaním sa upratú pozostatky predchádzajúcej verzie (aj zo ZIP-u):
; staré DLL a celý priečinok data s assetmi. Spúšťa sa LEN vtedy, keď je
; v cieľovom priečinku naozaj táto aplikácia – inak sa nemaže nič.
[InstallDelete]
Type: filesandordirs; Name: "{app}\data";  Check: JeToPriecinokAplikacie
Type: files;          Name: "{app}\*.dll"; Check: JeToPriecinokAplikacie

[Files]
Source: "{#MyBuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent

; Recepty a fotky sú v %APPDATA%\Theemis\Moje recepty\recepty\ a inštalátor
; ani odinštalátor sa ich nedotknú. Sekciu [UninstallDelete] na {userappdata}
; sem nikdy nepridávaj – zmazala by používateľovi všetky recepty.

[Code]
function JeToPriecinokAplikacie: Boolean;
begin
  Result := FileExists(ExpandConstant('{app}\{#MyAppExeName}'));
end;

function DirIsEmpty(const Dir: String): Boolean;
var
  FR: TFindRec;
begin
  Result := True;
  if FindFirst(AddBackslash(Dir) + '*', FR) then
  try
    repeat
      if (FR.Name <> '.') and (FR.Name <> '..') then
      begin
        Result := False;
        Exit;
      end;
    until not FindNext(FR);
  finally
    FindClose(FR);
  end;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Dir: String;
begin
  Result := True;
  if CurPageID = wpSelectDir then
  begin
    Dir := WizardDirValue;
    if DirExists(Dir) and not DirIsEmpty(Dir) and
       not FileExists(AddBackslash(Dir) + '{#MyAppExeName}') then
    begin
      Result := MsgBox(
        'V priečinku' + #13#10#13#10 + Dir + #13#10#13#10 +
        'sú už nejaké súbory a nevyzerá to na priečinok aplikácie '
        + '{#MyAppName}.' + #13#10 +
        'Naozaj chcete inštalovať sem?',
        mbConfirmation, MB_YESNO) = IDYES;
    end;
  end;
end;
