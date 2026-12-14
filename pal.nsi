!define INSTNAME "pal"			; used in Name, OutFile, VIAddVersionKey
!define INSTDESC "Portable Applications Launcher"	; used in Caption, VIAddVersionKey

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
Elements: functions and macro to launch the program
*/
!include ".\include\LaunchWrk.nsh"

Function .onInit
	Call InitConfig				; find/create ini, define main variables, ConfigMgr.nsh required
	${InitSelect} "skp" "false"	; exg|msg|skp true|false, skip target check, disable multiselect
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
