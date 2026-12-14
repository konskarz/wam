!define INSTNAME "pai"			; used in Name, OutFile, VIAddVersionKey
!define INSTDESC "Portable Applications Installer"	; used in Caption, VIAddVersionKey

/*
Requirements: ${INSTNAME}, ${INSTDESC}, ${INSTVERS}, ${DINIPATH}
Elements: Installer attributes, main variables and functions to read ini and cmd
*/
!include ".\include\ConfigMgr.nsh"

/*
SelectMgr.nsh is required to compile this script
Requirements: ConfigMgr.nsh
Elements: variables and functions to init and manage installer sections and pages
*/
!include ".\include\SelectMgr.nsh"

/*
Requirements: ConfigMgr.nsh
Elements: functions and macro to process installation
*/
!include ".\include\InstallWrk.nsh"

Var UPD	; update installation type

Function .onInit
	Call InitConfig					; find/create ini, define main variables, ConfigMgr.nsh required
	${IsOption} "/U" $UPD			; ConfigMgr.nsh required
	StrCmp "$UPD" "true" Update
		${InitSelect} "msg" "true"	; make selectable only sections with missing target, enable multiselect, SelectMgr.nsh required
		Return
	Update:
	${InitSelect} "exg" "true"		; make selectable only sections with existing target, enable multiselect, SelectMgr.nsh required
FunctionEnd

Function Install
	Call InitInstall
	IfErrors 0 +2
		Return
	StrCmp "$UPD" "true" +3
		Call ProcessInstall
		Return
	Call ProcessUpdate
FunctionEnd

Function ProcessInstall
	Call ProcessSource
	IfErrors +2
		Call ProcessTarget
FunctionEnd

Function ProcessTarget
	Call ProcessExtract
	Call ProcessRename
	Call ProcessExecute
	Call ProcessCleanup
FunctionEnd

Function ProcessUpdate
	Call UpdateSource
	IfErrors +2
		Call UpdateTarget
FunctionEnd

Function UpdateTarget
	Push $0										; directory or file to update
	${ReadAndExpandINIEntry} "$IST" "upd" $0	; ConfigMgr.nsh, InstallWrk.nsh($IST) required
	IfErrors 0 +3
		Pop $0
		Return
	IfFileExists "$0" 0 BakDone
		IfFileExists "$0.bak\*.*" 0 +2
			RMDir /r "$0.bak"
		${ProcessDelRen} "$0" "$0.bak"			; del file (directory is already removed), ren directory/file, InstallWrk.nsh required
	BakDone:
	ClearErrors
	Exch $0
	Call ProcessTarget
	Exch $0
	IfErrors Errors
		IfFileExists "$0.bak\*.*" 0 +2
			RMDir /r "$0.bak"
		IfFileExists "$0.bak" 0 +2
			Delete "$0.bak"
		Pop $0
		Return
	Errors:
	DetailPrint "Restore: $0"
	IfFileExists "$0.bak" 0 ResDone
		IfFileExists "$0\*.*" 0 +2
			RMDir /r "$0"
		${ProcessDelRen} "$0.bak" "$0"			; del file (directory is already removed), ren directory/file, InstallWrk.nsh required
	ResDone:
	SetErrors
	Pop $0
FunctionEnd
