; Uses global variables initialized by InitInstaller.nsh: $EXEROOT, $DOWNLOADS, $CommandLineParameters, $INI, $INIDIR.

!ifndef CONFIGURATIONACCESS_INCLUDED
!define CONFIGURATIONACCESS_INCLUDED

!include "WordFunc.nsh"
!include "FileFunc.nsh"

!define ExpandEnvStrPlus '!insertmacro ExpandEnvStrPlus'

!macro ExpandEnvStrPlus _STRING _RESULT
	StrCmp "${_STRING}" "" +4
		Push ${_STRING}
		Call ExpandEnvStrPlus
		Pop ${_RESULT}
!macroend

Function ExpandEnvStrPlus
	Exch $0
	${WordReplace} "$0" "%EXEDIR%" "$EXEDIR" "+" $0
	${WordReplace} "$0" "%EXEROOT%" "$EXEROOT" "+" $0
	${WordReplace} "$0" "%INIDIR%" "$INIDIR" "+" $0
	${WordReplace} "$0" "%INSTDIR%" "$INSTDIR" "+" $0
	${WordReplace} "$0" "%DOCUMENTS%" "$DOCUMENTS" "+" $0
	${WordReplace} "$0" "%DOWNLOADS%" "$DOWNLOADS" "+" $0
	${WordReplace} "$0" "%LOCALAPPDATA%" "$LOCALAPPDATA" "+" $0
	ExpandEnvStrings $0 "$0"
	Exch $0
FunctionEnd

!define ReadIniEntry '!insertmacro ReadIniEntry'

; Sets the error flag if the entry is missing or empty.
!macro ReadIniEntry _SECTION _ENTRY _RESULT
	ReadINIStr ${_RESULT} "$INI" ${_SECTION} ${_ENTRY}
	StrCmp "${_RESULT}" "" 0 +2
		SetErrors
!macroend

!define ReadAndExpandIniEntry '!insertmacro ReadAndExpandIniEntry'

!macro ReadAndExpandIniEntry _SECTION _ENTRY _RESULT
	${ReadIniEntry} ${_SECTION} ${_ENTRY} ${_RESULT}
	${ExpandEnvStrPlus} ${_RESULT} ${_RESULT}
!macroend

!define ReadOption '!insertmacro ReadOption'

; Overrides _RESULT only if the option is present.
; Does not propagate the error flag to the caller.
!macro ReadOption _OPTION _RESULT
	Push ${_OPTION}
	Call ReadOption
	IfErrors +2
		Pop ${_RESULT}
!macroend

!define IsOption '!insertmacro IsOption'

; Sets _RESULT to "true" only if the option is present.
; Does not propagate the error flag to the caller.
!macro IsOption _OPTION _RESULT
	Push ${_OPTION}
	Call ReadOption
	IfErrors +3
		Pop ${_RESULT}
		StrCpy ${_RESULT} "true"
!macroend

Function ReadOption
	Exch $0
	${GetOptionsS} "$CommandLineParameters" "$0" $0
	IfErrors Done
		Exch $0
		Return
	Done:
	Pop $0
	SetErrors
FunctionEnd

!endif