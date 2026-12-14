!ifndef WAM_CONFIGMGR_INCLUDED
!define WAM_CONFIGMGR_INCLUDED

!include "WordFunc.nsh"
!include "FileFunc.nsh"

; Uses global variables initialized by InitMgr.nsh: $EDR, $DLS, $CMD, $INI, $IND.
!define ExpandEnvStrPlus '!insertmacro ExpandEnvStrPlus'

!macro ExpandEnvStrPlus _STRING _RESULT
	StrCmp "'${_STRING}'" "''" +4
		Push ${_STRING}
		Call ExpandEnvStrPlus
		Pop ${_RESULT}
!macroend

Function ExpandEnvStrPlus
	Exch $0
	${WordReplace} "$0" "%ROOT%" "$EDR" "+" $0
	${WordReplace} "$0" "%DOWNLOADS%" "$DLS" "+" $0
	${WordReplace} "$0" "%INIDIR%" "$IND" "+" $0
	${WordReplace} "$0" "%EXEDIR%" "$EXEDIR" "+" $0
	${WordReplace} "$0" "%INSTDIR%" "$INSTDIR" "+" $0
	${WordReplace} "$0" "%DOCUMENTS%" "$DOCUMENTS" "+" $0
	${WordReplace} "$0" "%LOCALAPPDATA%" "$LOCALAPPDATA" "+" $0
	ExpandEnvStrings $0 "$0"		; result input
	Exch $0
FunctionEnd

!define ReadOption '!insertmacro ReadOption'

!macro ReadOption _OPTION _RESULT
	Push ${_OPTION}
	Call ReadOption
	IfErrors +2						; no cmd/option, stack is empty
		Pop ${_RESULT}				; empty stack
!macroend

Function ReadOption
	Exch $0							; _option, $0 on top of the stack
	Push $1							; _temp, $1 on top of the stack
	StrCmp "'$CMD'" "''" Errors
	${GetOptionsS} "$CMD" "$0" $1	; blank _temp if no/blank option
	IfErrors Errors					; no option
		Exch $1						; restore $1, _temp on top of the stack
		Exch						; $0 on top of the stack
		Pop $0						; restore $0, _temp on top of the stack
		Return
	Errors:
	Pop $1							; restore $1, $0 on top of the stack
	Pop $0							; restore $0, stack is empty
	SetErrors
FunctionEnd

!define IsOption '!insertmacro IsOption'

!macro IsOption _OPTION _RESULT
	Push ${_OPTION}
	Call ReadOption
	IfErrors +3						; no cmd/option, stack is empty
		Pop ${_RESULT}				; empty stack
		StrCpy ${_RESULT} "true"
!macroend

!define ReadIniEntry '!insertmacro ReadIniEntry'

!macro ReadIniEntry _SECTION _ENTRY _RESULT
	ReadINIStr ${_RESULT} "$INI" ${_SECTION} ${_ENTRY}
	StrCmp "'${_RESULT}'" "''" 0 +2
		SetErrors
!macroend

!define ReadAndExpandIniEntry '!insertmacro ReadAndExpandIniEntry'

!macro ReadAndExpandIniEntry _SECTION _ENTRY _RESULT
	${ReadIniEntry} ${_SECTION} ${_ENTRY} ${_RESULT}
	${ExpandEnvStrPlus} ${_RESULT} ${_RESULT}
!macroend

!define IfTarget '!insertmacro IfTarget'

!macro IfTarget _SECTION _FUNCTION
	Push $0							; target/function
	${ReadAndExpandIniEntry} "${_SECTION}" "trg" $0
	IfErrors +4
		IfFileExists "$0" 0 +3
			GetFunctionAddress $0 ${_FUNCTION}
			Call $0
	Pop $0
!macroend

!endif