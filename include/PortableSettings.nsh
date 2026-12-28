!ifndef PORTABLESETTINGS_INCLUDED
!define PORTABLESETTINGS_INCLUDED

!include "FileFunc.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\ExecuteToLog.nsh"

!define DeployFiles '!insertmacro DeployFiles'

!macro DeployFiles _SOURCE _DESTINATION
	Push `${_SOURCE}`
	Push `${_DESTINATION}`
	Call DeployFiles
!macroend

Function DeployFiles
	Exch $0
	Exch
	Exch $1
	Exch
	IfFileExists "$1" 0 Done
		CreateDirectory "$0"
		CopyFiles /SILENT "$1\*.*" "$0"
		${Locate} "$0" "/L=F" "ResetFileAttributes"
	Done:
	Pop $0
	Pop $1
FunctionEnd

Function ResetFileAttributes ; $R9 = FILE
	SetFileAttributes $R9 0
	Push $0
FunctionEnd

!define ModifyRegistry '!insertmacro ModifyRegistry'

!macro ModifyRegistry _SECTION
	Push `${_SECTION}`
	Call ModifyRegistry
!macroend

Function ModifyRegistry
	Exch $0
	Push $1
	${ReadAndExpandIniEntry} "$0" "rsp" $1
	IfErrors Done
		IfFileExists "$1" 0 Done
			${ExecuteToLog} '"$SYSDIR\reg.exe" import "$1"'
	Done:
	Pop $1
	Pop $0
FunctionEnd

!endif
