!define INSTNAME "pal"								; used in Name, OutFile, VIAddVersionKey
!define INSTDESC "Portable Applications Launcher"	; used in Caption, VIAddVersionKey

; Shared installer configuration and application initialization.
!include ".\include\InitMgr.nsh"
; Variables and functions to initialize and manage installer sections and pages.
!include ".\include\SelectMgr.nsh"
; Functions and macro to launch the program.
!include ".\include\LaunchWrk.nsh"

Function .onInit
	Call InitConfig
	${InitSelect} "skp" "false"	; skip target check, disable multiselect
FunctionEnd

Function Install
	Call InitLaunch
	IfErrors 0 +2
		Return
	Call IsRunning
	IfErrors +3
		Call ExecuteAndContinue
		Return
	Call IsSimple
	IfErrors +3
		Call ExecuteAndContinue
		Return
	Call IsSemiPortable
	IfErrors +4
		Call ProcessSetup
		Call ExecuteAndContinue
		Return
	Call ProcessBackup
	Call ProcessSetup
	Call ExecuteAndWait
	Call ProcessRemove
	Call ProcessRestore
FunctionEnd
