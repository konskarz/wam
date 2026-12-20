!ifndef ENVIRONMENT_INCLUDED
!define ENVIRONMENT_INCLUDED

!include "WordFunc.nsh"

!define SetPath '!insertmacro SetPath'

!macro SetPath _PATH
	Push ${_PATH}
	Call SetPath
!macroend

Function SetPath
	Exch $0 ; additional path
	Push $1 ; result
	Push $2 ; path
	ReadEnvStr $2 "PATH"
	StrCpy $2 "$0;$2"
	System::Call 'KERNEL32::SetEnvironmentVariable(t "PATH", t "$2")i.r1'
	StrCmp $1 0 0 +2
		DetailPrint "Error setting PATH variable"
	Pop $2
	Pop $1
	Pop $0
FunctionEnd

Function SetEnv ; $3 = statement
	Push $0 ; result
	Push $1 ; name
	Push $2 ; value
	${WordFind} "$3" "=" "+01" $1
	${WordFind} "$3" "=" "+02}*" $2
	StrCmp "$1" "" Done
	StrCmp "$2" "" Done
		IfFileExists "$2" +2
			CreateDirectory "$2"
		System::Call 'KERNEL32::SetEnvironmentVariable(t "$1", t "$2")i.r0'
		StrCmp $0 0 0 Done
			DetailPrint "Error setting $1 variable"
	Done:
	Pop $2
	Pop $1
	Pop $0
FunctionEnd

!endif