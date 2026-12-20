!ifndef LOOPTHROUGHVALUES_INCLUDED
!define LOOPTHROUGHVALUES_INCLUDED

!include "WordFunc.nsh"

!define LoopThroughValues '!insertmacro LoopThroughValues'

!macro LoopThroughValues _VALUES _DELIMITER _FUNCTION
	Push $0
	Push `${_VALUES}`
	Push `${_DELIMITER}`
	GetFunctionAddress $0 ${_FUNCTION}
	Push $0
	Exch 2
	Call LoopThroughValues
	Pop $0
!macroend

Function LoopThroughValues
	ClearErrors
	Exch $0 ; _VALUES
	Exch
	Exch $1 ; _DELIMITER
	Exch
	Exch 2
	Exch $2 ; _FUNCTION
	Exch 2
	Push $3 ; _VALUE
	Push $4 ; _INDEX

	StrCpy $4 1
	Loop:
		StrCmp "$0" "" Done
		${WordFind} "$0" "$1" "+01" $3 ; value
		${WordFind} "$0" "$1" "+02}*" $0 ; next value
		Call $2
		StrCmp $0 $3 Done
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