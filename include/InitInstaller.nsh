!define DEFAULTINSTDIR "$LOCALAPPDATA\konskarz.wam"

Name "${INSTNAME}"
OutFile "dist\${INSTNAME}.exe"
SetCompressor /SOLID /FINAL lzma
SetOverwrite ifnewer
RequestExecutionLevel user
InstallDir "${DEFAULTINSTDIR}"

SubCaption 0 " "
SubCaption 1 " "
SubCaption 2 " "
SubCaption 3 " "
SubCaption 4 " "
ShowInstDetails show
WindowIcon off
SpaceTexts none

Var Title
Var Intro
Var Info
Var Brand
Var Install
Var Cancel
Var Close

Caption "$Title"
ComponentText "$Intro" "" "$Info"
BrandingText "$Brand"
InstallButtonText "$Install"
MiscButtonText "" "" "$Cancel" "$Close"

Var CMD
Var EXENAME
Var EXEROOT
Var INIDIR
Var DOWNLOADS
Var INI
Var DELIMITER

!include "WordFunc.nsh"
!include "FileFunc.nsh"
!include "WinCore.nsh"
!include ".\include\ConfigurationAccess.nsh"

Function InitInstaller
	${GetParameters} $CMD
	Call HandleElevation
	${GetBaseName} "$EXEFILE" $EXENAME
	${GetRoot} "$EXEDIR" $EXEROOT
	StrCpy $INIDIR "$EXEDIR"
	GetKnownFolderPath $DOWNLOADS ${FOLDERID_Downloads}
	IfErrors 0 +2
		StrCpy $DOWNLOADS "$DOCUMENTS\Downloads"
	${ExpandEnvStrPlus} "$CMD" $CMD
	Call DefineIni
	${GetParent} "$INI" $INIDIR
	Call DefineInstDir
	${ReadIniEntry} "$EXENAME" "delimiter" $DELIMITER
	IfErrors 0 +2
		StrCpy $DELIMITER ";"
	${ReadAndExpandIniEntry} "$EXENAME" "title" $Title
	IfErrors 0 +2
		StrCpy $Title "${INSTTITLE}"
	${ReadAndExpandIniEntry} "$EXENAME" "intro" $Intro
	IfErrors 0 +2
		StrCpy $Intro "${INSTINTRO}"
	${ReadAndExpandIniEntry} "$EXENAME" "info" $Info
	IfErrors 0 +2
		StrCpy $Info "${INSTINFO}"
	${ReadAndExpandIniEntry} "$EXENAME" "brand" $Brand
	IfErrors 0 +2
		StrCpy $Brand "Nullsoft Install System ${NSIS_VERSION}"
	${ReadAndExpandIniEntry} "$EXENAME" "install" $Install
	IfErrors 0 +2
		StrCpy $Install "${INSTINSTALL}"
	${ReadAndExpandIniEntry} "$EXENAME" "cancel" $Cancel
	IfErrors 0 +2
		StrCpy $Cancel "Cancel"
	${ReadAndExpandIniEntry} "$EXENAME" "close" $Close
	IfErrors 0 +2
		StrCpy $Close "&Close"
FunctionEnd

Function HandleElevation
	Push $0
	StrCpy $0 ""
	${IsOption} "/E"
	IfErrors Done
		StrCpy $0 "$CMD "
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
		StrCpy $INI "$INIDIR\$EXENAME.ini"
		IfFileExists "$INI" Done
			SetOutPath $INIDIR
			File "/oname=$INI" "resources\${INSTNAME}.ini"
	Done:
FunctionEnd

Function DefineInstDir
	StrCmp "$INSTDIR" "${DEFAULTINSTDIR}" +2
		Return ; modified with /D=path switch
	${ReadAndExpandIniEntry} "$EXENAME" "instdir" $INSTDIR
	IfErrors 0 Defined
		StrCpy $INSTDIR "${DEFAULTINSTDIR}"
		Return
	Defined:
	Push $R9 ; path, $R0-$R9 not used by GetDrives
	${WordFind} "$INSTDIR" "[locate]" "E+1}" $R9
	IfErrors Done
		StrCpy $INSTDIR "${DEFAULTINSTDIR}"
		${GetDrives} "ALL" "ResolveInstDir"
	Done:
	Pop $R9
FunctionEnd

Function ResolveInstDir ; $9 = drive, $R9 = path
	IfFileExists "$9$R9" Found
		Push $0
		Return
	Found:
	StrCpy $INSTDIR "$9$R9"
	Push StopGetDrives
FunctionEnd
