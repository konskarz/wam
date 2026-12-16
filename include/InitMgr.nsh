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
ComponentText "$INSTDIR" "" "Applications:" ; implicit components page
ShowInstDetails show

Var CMD	; command line parameters
Var DLS	; downloads directory
Var EDR	; installer drive
Var IND	; installer configuration file directory
Var INI	; installer configuration file
Var DLM	; delimiter for lists of items
Var AUT	; sections to process automatically

!include "WordFunc.nsh"
!include "FileFunc.nsh"
!include "WinCore.nsh"
!include ".\include\ConfigMgr.nsh"

!define LocateDrive '!insertmacro LocateDrive'

Function InitConfig
	${GetParameters} $CMD
	Call HandleElevation
	GetKnownFolderPath $DLS ${FOLDERID_Downloads}
	IfErrors 0 +2
		StrCpy $DLS "$DOCUMENTS\Downloads"
	${GetRoot} "$EXEDIR" $EDR
	StrCpy $IND "$EXEDIR"
	${ExpandEnvStrPlus} "$CMD" $CMD
	Call DefineIni
	${GetParent} "$INI" $IND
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
		StrCpy $INI "$EXEDIR\${INSTNAME}.ini"
		IfFileExists "$INI" Done
			SetOutPath $EXEDIR
			File "resources\${INSTNAME}.ini"
	Done:
FunctionEnd

Function DefineInstDir
	StrCmp "$INSTDIR" "${DEFAULTINSTDIR}" +2
		Return			; modified with /D=path switch
	${ReadAndExpandINIEntry} "${INSTNAME}" "dir" $INSTDIR
	IfErrors 0 Defined
		StrCpy $INSTDIR "${DEFAULTINSTDIR}"
		Return
	Defined:
	Push $R9			; path, $R0-$R9 not used by GetDrives
	${WordFind} "$INSTDIR" "[locate]" "E+1}" $R9
	IfErrors Done
		StrCpy $INSTDIR "${DEFAULTINSTDIR}"
		${GetDrives} "ALL" "FindPath"
	Done:
	Pop $R9
FunctionEnd

Function FindPath		; $9 = drive, $R9 = path
	IfFileExists "$9$R9" Found
		Push $0
		Return
	Found:
	StrCpy $INSTDIR "$9$R9"
	Push StopGetDrives
FunctionEnd
