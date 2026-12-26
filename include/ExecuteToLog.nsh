!ifndef EXECUTETOLOG_INCLUDED
!define EXECUTETOLOG_INCLUDED

!define ExecuteToLog '!insertmacro ExecuteToLog'

!macro ExecuteToLog _COMMAND
	Push '${_COMMAND}'
	Call ExecuteToLog
!macroend

Function ExecuteToLog
	Exch $0
	DetailPrint 'Execute: $0'
	nsExec::ExecToLog /OEM '$0'
	Pop $0
	StrCmp $0 0 Done
		DetailPrint "Status: $0"
		SetErrors
	Done:
	Pop $0
FunctionEnd

!endif