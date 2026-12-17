!define INSTNAME "pai"
!define INSTDESC "Portable Applications Installer"

Var UPD

!include ".\include\InitInstaller.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\InitComponents.nsh"
!include ".\include\Installation.nsh"

Function .onInit
	Call InitInstaller
	${IsOption} "/U" $UPD
	StrCmp "$UPD" "true" Update
		${InitComponents} ${MISSING_TARGETS} ${MULTIPLE_SELECTION}
		Return
	Update:
	${InitComponents} ${EXISTING_TARGETS} ${MULTIPLE_SELECTION}
FunctionEnd

Function Install
	Call InitInstall
	IfErrors 0 +2
		Return
	StrCmp "$UPD" "true" Update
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
