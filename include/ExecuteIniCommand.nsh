!ifndef EXECUTEINICOMMAND_INCLUDED
!define EXECUTEINICOMMAND_INCLUDED

!include ".\include\ConfigurationAccess.nsh"
!include ".\include\ExecuteToLog.nsh"

!define ExecuteIniCommand '!insertmacro ExecuteIniCommand'

!macro ExecuteIniCommand _SECTION _KEY
	Push `${_SECTION}`
	Push `${_KEY}`
	Call ExecuteIniCommand
!macroend

Function ExecuteIniCommand
	Exch $0 ; _KEY
	Exch
	Exch $1 ; _SECTION
	Push $2 ; command
	${ReadAndExpandIniEntry} "$1" "$0" $2
	IfErrors Done
		Push '$2'
		Call ExecuteToLog
	Done:
	Pop $2
	Pop $1
	Pop $0
FunctionEnd

!endif