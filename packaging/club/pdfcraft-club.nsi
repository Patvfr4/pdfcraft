; Installer for the club build of PdfCraft, run silently by Gidari (/S).
; makensis /DVERSION=0.23.1-club.3 /DSRC=<folder with PdfCraft.exe> /DOUT=<setup.exe> pdfcraft-club.nsi
Unicode true
SetCompressor /SOLID lzma
!include "MUI2.nsh"
!include "x64.nsh"

Name "PdfCraft"
OutFile "${OUT}"
InstallDir "$PROGRAMFILES64\PdfCraft"
RequestExecutionLevel admin
!define UNINST "Software\Microsoft\Windows\CurrentVersion\Uninstall\PdfCraft"
!define MUI_ICON "${SRC}\pdfcraft.ico"
!define MUI_UNICON "${SRC}\pdfcraft.ico"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "French"

Section "PdfCraft"
  SetRegView 64
  SetShellVarContext all
  SetOutPath "$INSTDIR"
  File "${SRC}\PdfCraft.exe"
  File "${SRC}\pdfcraft.ico"
  File "${SRC}\pdfcraft-document.ico"
  File "${SRC}\LICENSE-MIT"
  File "${SRC}\LICENSE-APACHE"
  File "${SRC}\ATTRIBUTION.md"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortCut "$SMPROGRAMS\PdfCraft.lnk" "$INSTDIR\PdfCraft.exe"
  ; Offered to open PDFs (Windows asks the user before changing the default).
  WriteRegStr HKLM "Software\Classes\PdfCraft.Document" "" "Document PDF"
  WriteRegStr HKLM "Software\Classes\PdfCraft.Document\DefaultIcon" "" "$INSTDIR\pdfcraft-document.ico"
  WriteRegStr HKLM "Software\Classes\PdfCraft.Document\shell\open\command" "" '"$INSTDIR\PdfCraft.exe" "%1"'
  WriteRegStr HKLM "Software\Classes\.pdf\OpenWithProgids" "PdfCraft.Document" ""
  WriteRegStr HKLM "Software\Classes\Applications\PdfCraft.exe\SupportedTypes" ".pdf" ""
  ; Gidari reads the installed version here (nom_registre "PdfCraft").
  WriteRegStr HKLM "${UNINST}" "DisplayName" "PdfCraft"
  WriteRegStr HKLM "${UNINST}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKLM "${UNINST}" "DisplayIcon" "$INSTDIR\PdfCraft.exe"
  WriteRegStr HKLM "${UNINST}" "Publisher" "Les Labourdins d'Ustaritz (édition club de PdfCraft)"
  WriteRegStr HKLM "${UNINST}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${UNINST}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKLM "${UNINST}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKLM "${UNINST}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINST}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  SetRegView 64
  SetShellVarContext all
  Delete "$SMPROGRAMS\PdfCraft.lnk"
  DeleteRegKey HKLM "Software\Classes\PdfCraft.Document"
  DeleteRegValue HKLM "Software\Classes\.pdf\OpenWithProgids" "PdfCraft.Document"
  DeleteRegKey HKLM "Software\Classes\Applications\PdfCraft.exe"
  DeleteRegKey HKLM "${UNINST}"
  RMDir /r "$INSTDIR"
SectionEnd
