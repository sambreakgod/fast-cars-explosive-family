Unicode True
Name "Fast Cars Explosive Family"
OutFile "../build/FastCars-1.8.0-Setup.exe"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\BreakGod\FastCars"
SetCompressor /SOLID lzma
VIProductVersion "1.8.0.0"
VIAddVersionKey "ProductName" "Fast Cars Explosive Family"
VIAddVersionKey "CompanyName" "BreakGod Studios"
VIAddVersionKey "LegalCopyright" "BreakGod Studios"
VIAddVersionKey "FileDescription" "Beta Ready Setup"
VIAddVersionKey "FileVersion" "1.8.0"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\BreakGodFastCars"
Page instfiles
UninstPage uninstConfirm
UninstPage instfiles
Section
  SetOutPath "$INSTDIR"
  File "../build/windows/FastCars.exe"
  File "../build/windows/FastCars.pck"
  File "../build/windows/README.md"
  File "../build/windows/BETA.md"
  File "../build/windows/ASSETS.md"
  File "../build/windows/OFL.txt"
  File "../build/windows/GODOT-LICENSE.txt"
  File "../build/windows/GODOT-COPYRIGHT.txt"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\Fast Cars Explosive Family.lnk" "$INSTDIR\FastCars.exe"
  WriteRegStr HKCU "${KEY}" "DisplayName" "Fast Cars Explosive Family"
  WriteRegStr HKCU "${KEY}" "DisplayVersion" "1.8.0"
  WriteRegStr HKCU "${KEY}" "Publisher" "BreakGod Studios"
  WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\FastCars.exe"
  WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
SectionEnd
Section "Uninstall"
  Delete "$SMPROGRAMS\Fast Cars Explosive Family.lnk"
  Delete "$INSTDIR\FastCars.exe"
  Delete "$INSTDIR\FastCars.pck"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\BETA.md"
  Delete "$INSTDIR\ASSETS.md"
  Delete "$INSTDIR\OFL.txt"
  Delete "$INSTDIR\GODOT-LICENSE.txt"
  Delete "$INSTDIR\GODOT-COPYRIGHT.txt"
  Delete "$INSTDIR\Uninstall.exe"
  DeleteRegKey HKCU "${KEY}"
  RMDir "$INSTDIR"
SectionEnd
