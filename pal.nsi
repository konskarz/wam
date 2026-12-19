!define INSTNAME "pal"
!define INSTDESC "Portable Applications Launcher"

!include ".\include\InitInstaller.nsh"
!include ".\include\InitComponents.nsh"
!include ".\include\Launch.nsh"

Function .onInit
	Call InitInstaller
	${InitComponents} ${SKIP_TARGET_CHECK} ${SINGLE_SELECTION}
FunctionEnd

Function Install
	Call InitLaunch
	IfErrors 0 +2
		Return
	Call IsRunning
	IfErrors NotRunning
		Call ExecuteAndContinue
		Return
	NotRunning:
	Call IsSimple
	IfErrors NotSimple
		Call ProcessSetup
		Call ExecuteAndContinue
		Return
	NotSimple:
	Call ProcessBackup
	Call ProcessSetup
	Call ExecuteAndWait
	Call ProcessRemove
	Call ProcessRestore
FunctionEnd
