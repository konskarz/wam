!define DEFAULTINSTDIR "$LOCALAPPDATA\konskarz.wam"

Name "${INSTNAME}"
OutFile "dist\${INSTNAME}.exe"
SetCompressor /SOLID /FINAL lzma
SetOverwrite ifnewer
RequestExecutionLevel user
InstallDir "${DEFAULTINSTDIR}"

Caption "${INSTDESC}"
WindowIcon off
SpaceTexts none
BrandingText " "

SubCaption 0 " "
SubCaption 1 " "
SubCaption 2 " "
SubCaption 3 " "
SubCaption 4 " "
ComponentText "$INSTDIR" "" "Applications:"
ShowInstDetails show

Var CommandLineParameters
Var EXEROOT
Var INIDIR
Var DOWNLOADS
Var INI ; installer configuration file
Var DLM ; delimiter for lists of items
Var AUT ; sections to process automatically

!include "WordFunc.nsh"
!include "FileFunc.nsh"
!include "WinCore.nsh"
!include ".\include\ConfigurationAccess.nsh"

Function InitInstaller
	${GetParameters} $CommandLineParameters
	Call HandleElevation
	${GetRoot} "$EXEDIR" $EXEROOT
	StrCpy $INIDIR "$EXEDIR"
	GetKnownFolderPath $DOWNLOADS ${FOLDERID_Downloads}
	IfErrors 0 +2
		StrCpy $DOWNLOADS "$DOCUMENTS\Downloads"
	${ExpandEnvStrPlus} "$CommandLineParameters" $CommandLineParameters
	Call DefineIni
	${GetParent} "$INI" $INIDIR
	Call DefineInstDir
	${ReadINIEntry} "${INSTNAME}" "dlm" $DLM
	${ReadINIEntry} "${INSTNAME}" "aut" $AUT
	ClearErrors
	${ReadOption} "/dlm=" $DLM
	${ReadOption} "/A=" $AUT
	StrCmp "$DLM" "" 0 +2
		StrCpy $DLM ";"
FunctionEnd

Function HandleElevation
	Push $0
	StrCpy $0 ""
	${IsOption} "/E" $0
	StrCmp "$0" "true" 0 Done
		StrCpy $0 "$CommandLineParameters "
		${WordReplace} "$0" "/E " "" "+" $0
		StrCmp "$INSTDIR" "${DEFAULTINSTDIR}" +2
			StrCpy $0 "$0 /D=$INSTDIR"
		ExecShell "runas" "$EXEPATH" "$0"
		Quit
	Done:
	Pop $0	
FunctionEnd

Function DefineIni
	${ReadOption} "/C=" $INI
	IfFileExists "$INI" Done
		StrCpy $INI "$INIDIR\${INSTNAME}.ini"
		IfFileExists "$INI" Done
			SetOutPath $INIDIR
			File "resources\${INSTNAME}.ini"
	Done:
FunctionEnd

Function DefineInstDir
	StrCmp "$INSTDIR" "${DEFAULTINSTDIR}" +2
		Return ; modified with /D=path switch
	${ReadAndExpandINIEntry} "${INSTNAME}" "dir" $INSTDIR
	IfErrors 0 Defined
		StrCpy $INSTDIR "${DEFAULTINSTDIR}"
		Return
	Defined:
	Push $R9 ; path, $R0-$R9 not used by GetDrives
	${WordFind} "$INSTDIR" "[locate]" "E+1}" $R9
	IfErrors Done
		StrCpy $INSTDIR "${DEFAULTINSTDIR}"
		${GetDrives} "ALL" "FindPath"
	Done:
	Pop $R9
FunctionEnd

Function FindPath ; $9 = drive, $R9 = path
	IfFileExists "$9$R9" Found
		Push $0
		Return
	Found:
	StrCpy $INSTDIR "$9$R9"
	Push StopGetDrives
FunctionEnd
