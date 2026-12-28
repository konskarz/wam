!ifndef EXECUTEINICOMMANDS_INCLUDED
!define EXECUTEINICOMMANDS_INCLUDED

!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughIniEntries.nsh"
!include ".\include\ExecuteToLog.nsh"

!define ExecuteIniCommands '!insertmacro ExecuteIniCommands'

!macro ExecuteIniCommands _SECTION _PREFIX
    ${LoopThroughIniEntries} `${_SECTION}` `${_PREFIX}` "ExecuteEntry"
!macroend

Function ExecuteEntry ; $3 = ENTRY, $4 = INDEX
	${ExpandEnvStrPlus} "$3" $3
	${ExecuteToLog} '$3'
FunctionEnd

!endif
