!ifndef EXECUTETOLOG_INCLUDED
!define EXECUTETOLOG_INCLUDED

!define ExecuteToLog '!insertmacro ExecuteToLog'

!macro ExecuteToLog _COMMAND
	Push $0
	!insertmacro ExecuteToLogWithStatus '${_COMMAND}' $0
	Pop $0
!macroend

!define ExecuteToLogWithStatus '!insertmacro ExecuteToLogWithStatus'

!macro ExecuteToLogWithStatus _COMMAND _STATUS
	Push '${_COMMAND}'
	Call ExecuteToLog
	Pop ${_STATUS}
!macroend

Function ExecuteToLog
	Exch $0
	DetailPrint 'Execute: $0'
	nsExec::ExecToLog /OEM '$0'
	Pop $0
	Exch $0
FunctionEnd

!endif