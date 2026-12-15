!define INSTNAME "pai"
!define INSTDESC "Portable Applications Installer"

Var UPD

!include ".\include\InitMgr.nsh"
!include ".\include\ConfigMgr.nsh"
!include ".\include\SelectMgr.nsh"
!include ".\include\InstallWrk.nsh"

Function .onInit
	Call InitConfig
	${IsOption} "/U" $UPD
	StrCmp "$UPD" "true" Update
		${InitSelect} "msg" "true"	; sections with missing targets selectable; multiselect
		Return
	Update:
	${InitSelect} "exg" "true"		; sections with existing targets selectable; multiselect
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

Function ProcessUpdate
	Call UpdateSource
	IfErrors +2
		Call UpdateTarget
FunctionEnd
