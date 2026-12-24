!ifndef FIXPATHINIENTRIES_INCLUDED
!define FIXPATHINIENTRIES_INCLUDED

; Uses global variable initialized by InitInstaller.nsh: $DELIMITER.

!addPluginDir ".\external\NewTextReplace"

!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughINIEntries.nsh"
!include ".\include\FixPath.nsh"

!define FixPathINIEntries '!insertmacro FixPathINIEntries'

!macro FixPathINIEntries _SECTION
	Push `${_SECTION}`
	Call FixPathINIEntries
!macroend

Function FixPathINIEntries
	Exch $0 ; _SECTION
	${LoopThroughINIEntries} "$0" "fp" "FixPathEntry"
	newtextreplace::_Unload
	Pop $0
FunctionEnd

Function FixPathEntry ; $3 = ENTRY, $4 = INDEX
	${FixPath} "$3" "$DELIMITER" "ExpandEnvStrPlus"
FunctionEnd

!endif
