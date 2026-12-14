!define INSTNAME "pai"								; used in Name, OutFile, VIAddVersionKey
!define INSTDESC "Portable Applications Installer"	; used in Caption, VIAddVersionKey

Var UPD	; update mode

; Shared installer configuration and application initialization.
!include ".\include\InitMgr.nsh"
; Configuration management functions and macros.
!include ".\include\ConfigMgr.nsh"
; Variables and functions to initialize and manage installer sections and pages.
!include ".\include\SelectMgr.nsh"
; Functions and a macro for installation and update processing.
!include ".\include\InstallWrk.nsh"

Function .onInit
	Call InitConfig
	${IsOption} "/U" $UPD
	StrCmp "$UPD" "true" Update
		${InitSelect} "msg" "true"	; make only sections with missing targets selectable; enable multiselect
		Return
	Update:
	${InitSelect} "exg" "true"		; make only sections with existing targets selectable; enable multiselect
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
	Push $0							; directory or file to update
	${ReadAndExpandINIEntry} "$IST" "upd" $0
	IfErrors 0 +3
		Pop $0
		Return
	IfFileExists "$0" 0 BakDone
		IfFileExists "$0.bak\*.*" 0 +2
			RMDir /r "$0.bak"
		${ProcessDelRen} "$0" "$0.bak"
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
		${ProcessDelRen} "$0.bak" "$0"
	ResDone:
	SetErrors
	Pop $0
FunctionEnd
