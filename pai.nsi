!define INSTNAME "pai"
!define INSTTITLE "Portable Applications Installer"
!define INSTINTRO "$INSTDIR"
!define INSTINFO "Applications:"
!define INSTINSTALL "Install"

!include ".\include\InitInstaller.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\InitComponents.nsh"
!include ".\include\Installation.nsh"

Function .onInit
	Call InitInstaller
	${IsOption} "/U"
	IfErrors 0 Update
		${InitComponents} ${MISSING_TARGETS} ${MULTIPLE_SELECTION}
		Return
	Update:
	${InitComponents} ${EXISTING_TARGETS} ${MULTIPLE_SELECTION}
FunctionEnd

Function Install
	Call InitInstall
	IfErrors 0 +2
		Return
	${IsOption} "/U"
	IfErrors 0 Update
		Call ProcessInstall
		Return
	Update:
	Call ProcessUpdate
FunctionEnd

Function ProcessInstall
	Call ProcessSource
	IfErrors +2
		Call ProcessTarget
FunctionEnd

Function ProcessUpdate
	Call UpdateSource
	IfErrors +2
		Call UpdateTarget
FunctionEnd
