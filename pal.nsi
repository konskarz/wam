!define INSTNAME "pal"
!define INSTDESC "Portable Applications Launcher"

!include ".\include\InitMgr.nsh"
!include ".\include\SelectMgr.nsh"
!include ".\include\LaunchWrk.nsh"

Function .onInit
	Call InitConfig
	${InitSelect} ${SELECTMGR_SKIP_TARGET_CHECK} ${SELECTMGR_SINGLE_SELECTION}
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
