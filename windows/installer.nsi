Unicode True
!include "MUI2.nsh"

Name "NovaStream"
OutFile "..\output\NovaStream-Windows-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\NovaStream"
RequestExecutionLevel user
SetCompressor /SOLID lzma
!define MUI_ICON "runner\resources\app_icon.ico"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\NovaStream.exe"
VIProductVersion "1.0.0.0"
VIAddVersionKey "ProductName" "NovaStream"
VIAddVersionKey "FileDescription" "NovaStream Windows Installer"
VIAddVersionKey "FileVersion" "1.0.0"
VIAddVersionKey "LegalCopyright" "Based on Another IPTV Player (MIT)"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "French"
!insertmacro MUI_LANGUAGE "English"

Section "NovaStream"
  SetShellVarContext current
  SetOutPath "$INSTDIR"
  File /r "..\output\portable\*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateDirectory "$SMPROGRAMS\NovaStream"
  CreateShortcut "$SMPROGRAMS\NovaStream\NovaStream.lnk" "$INSTDIR\NovaStream.exe"
  CreateShortcut "$DESKTOP\NovaStream.lnk" "$INSTDIR\NovaStream.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NovaStreamWindows" "DisplayName" "NovaStream"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NovaStreamWindows" "DisplayVersion" "1.0.0"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NovaStreamWindows" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NovaStreamWindows" "DisplayIcon" "$INSTDIR\NovaStream.exe"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NovaStreamWindows" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NovaStreamWindows" "NoRepair" 1
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  Delete "$DESKTOP\NovaStream.lnk"
  Delete "$SMPROGRAMS\NovaStream\NovaStream.lnk"
  RMDir "$SMPROGRAMS\NovaStream"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NovaStreamWindows"
  ; Only remove the fixed application folder, never the download/data directory.
  RMDir /r "$LOCALAPPDATA\Programs\NovaStream"
SectionEnd
