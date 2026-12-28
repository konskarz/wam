!define INSTNAME "pal"
!define INSTTITLE "Portable Applications Launcher"
!define INSTINTRO "$INSTDIR"
!define INSTINFO "Applications:"
!define INSTINSTALL "Launch"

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
		Call ProcessEnvironment
		Call Execute
		Return
	NotRunning:
	Call IsFireAndForget
	IfErrors NotFireAndForget
		Call ProcessSetup
		Call ProcessEnvironment
		Call Execute
		Return
	NotFireAndForget:
	Call ProcessBackup
	Call ProcessSetup
	Call ProcessEnvironment
	Call ExecuteAndWait
	Call ProcessTeardown
	Call ProcessRestore
FunctionEnd
