!ifndef LOOPTHROUGHINIENTRIES_INCLUDED
!define LOOPTHROUGHINIENTRIES_INCLUDED

!include ".\include\ConfigurationAccess.nsh"

!define LoopThroughIniEntries '!insertmacro LoopThroughIniEntries'

!macro LoopThroughIniEntries _SECTION _PREFIX _FUNCTION
	Push $0
	Push `${_SECTION}`
	Push `${_PREFIX}`
	GetFunctionAddress $0 ${_FUNCTION}
	Push $0
	Exch 2
	Call LoopThroughIniEntries
	Pop $0
!macroend

Function LoopThroughIniEntries
	Exch $0 ; _SECTION
	Exch
	Exch $1 ; _PREFIX
	Exch
	Exch 2
	Exch $2 ; _FUNCTION
	Exch 2
	Push $3 ; _ENTRY
	Push $4 ; _INDEX

	StrCpy $4 1
	Loop:
		${ReadIniEntry} "$0" "$1$4" $3
		IfErrors Done
			Call $2
			StrCmp $4 0 Done
			IntOp $4 $4 + 1
			Goto Loop
	Done:
	Pop $4
	Pop $3
	Pop $2
	Pop $1
	Pop $0
FunctionEnd

!endif