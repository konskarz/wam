!ifndef EXECUTETOLOG_INCLUDED
!define EXECUTETOLOG_INCLUDED

Function ExecuteToLog
	Exch $0
	DetailPrint 'Execute: $0'
	nsExec::ExecToLog /OEM '$0'
	Pop $0
	StrCmp $0 0 +2
		SetErrors
	Pop $0
FunctionEnd

!endif