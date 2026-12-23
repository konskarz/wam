!ifndef PORTABLESETTINGS_INCLUDED
!define PORTABLESETTINGS_INCLUDED

; Uses global variable initialized by InitInstaller.nsh: $DELIMITER.

!addPluginDir ".\external\NewTextReplace"

!include "FileFunc.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughINIEntries.nsh"
!include ".\include\FixPath.nsh"
!include ".\include\ExecuteToLog.nsh"

!define DeployFiles '!insertmacro DeployFiles'

!macro DeployFiles _SOURCE _DESTINATION
	Push `${_SOURCE}`
	Push `${_DESTINATION}`
	Call DeployFiles
!macroend

Function DeployFiles
	Exch $0 ; _DESTINATION
	Exch
	Exch $1 ; _SOURCE
	Exch

	IfFileExists "$0" Done
		StrCmp "$1" "" Done
			IfFileExists "$1" 0 Done
				CreateDirectory "$0"
				CopyFiles /SILENT "$1\*.*" "$0"
				${Locate} "$0" "/L=F" "ResetFileAttributes"
	Done:
	Pop $0
	Pop $1
FunctionEnd

Function ResetFileAttributes ; $R9 = file
	SetFileAttributes $R9 0
	Push $0
FunctionEnd

!define ModifyFiles '!insertmacro ModifyFiles'

!macro ModifyFiles _SECTION
	Push `${_SECTION}`
	Call ModifyFiles
!macroend

Function ModifyFiles
	Exch $0 ; _SECTION
	${LoopThroughINIEntries} "$0" "fp" "FixPathEntry"
	newtextreplace::_Unload
	Pop $0
FunctionEnd

Function FixPathEntry ; $3 = ENTRY, $4 = INDEX
	${FixPath} "$3" "$DELIMITER" "ExpandEnvStrPlus"
FunctionEnd

!define ModifyRegistry '!insertmacro ModifyRegistry'

!macro ModifyRegistry _SECTION
	Push `${_SECTION}`
	Call ModifyRegistry
!macroend

Function ModifyRegistry
	Exch $0 ; _SECTION
	Push $1 ; REGISTRY_FILE
	${ReadAndExpandIniEntry} "$0" "psr" $1
	IfErrors Done
		IfFileExists "$1" 0 Done
			Push '"$SYSDIR\reg.exe" import "$1"'
			Call ExecuteToLog
	Done:
	Pop $1
	Pop $0
FunctionEnd

!endif
