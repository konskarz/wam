!ifndef FIXPATHINIENTRIES_INCLUDED
!define FIXPATHINIENTRIES_INCLUDED

; Uses global variable initialized by InitInstaller.nsh: $DELIMITER.

!addPluginDir ".\external\NewTextReplace"

!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughIniEntries.nsh"
!include ".\include\FixPath.nsh"

!define FixPathIniEntries '!insertmacro FixPathIniEntries'

!macro FixPathIniEntries _SECTION
	Push `${_SECTION}`
	Call FixPathIniEntries
!macroend

Function FixPathIniEntries
	Exch $0 ; _SECTION
	${LoopThroughIniEntries} "$0" "fp" "FixPathEntry"
	newtextreplace::_Unload
	Pop $0
FunctionEnd

Function FixPathEntry ; $3 = ENTRY, $4 = INDEX
	${FixPath} "$3" "$DELIMITER" "ExpandEnvStrPlus"
FunctionEnd

!endif
