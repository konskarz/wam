!ifndef CONFIGURATIONACCESS_INCLUDED
!define CONFIGURATIONACCESS_INCLUDED

; Uses global variables initialized by InitInstaller.nsh: $EXENAME, $EXEROOT, $INIDIR, $DOWNLOADS, $CMD, $INI.

!include "WordFunc.nsh"
!include "FileFunc.nsh"
!include ".\external\GetSectionNames.nsh"

!define LoopThroughIniSections '!insertmacro LoopThroughIniSections'

!macro LoopThroughIniSections _FUNCTION
	${GetSectionNames} "$INI" "${_FUNCTION}"
!macroend

!define ExpandEnvStrPlus '!insertmacro ExpandEnvStrPlus'

!macro ExpandEnvStrPlus _STRING _RESULT
	Push ${_STRING}
	Call ExpandEnvStrPlus
	Pop ${_RESULT}
!macroend

Function ExpandEnvStrPlus
	Exch $0
	StrCmp $0 "" Done
		${WordReplace} "$0" "%EXENAME%" "$EXENAME" "+" $0
		${WordReplace} "$0" "%EXEDIR%" "$EXEDIR" "+" $0
		${WordReplace} "$0" "%EXEROOT%" "$EXEROOT" "+" $0
		${WordReplace} "$0" "%INIDIR%" "$INIDIR" "+" $0
		${WordReplace} "$0" "%INSTDIR%" "$INSTDIR" "+" $0
		${WordReplace} "$0" "%DOCUMENTS%" "$DOCUMENTS" "+" $0
		${WordReplace} "$0" "%DOWNLOADS%" "$DOWNLOADS" "+" $0
		${WordReplace} "$0" "%LOCALAPPDATA%" "$LOCALAPPDATA" "+" $0
		ExpandEnvStrings $0 "$0"
	Done:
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

Function ReadOption
	Exch $0
	${GetOptionsS} "$CMD" "$0" $0
	IfErrors Done
		Exch $0
		Return
	Done:
	Pop $0
	SetErrors
FunctionEnd

!define IsOption '!insertmacro IsOption'

!macro IsOption _OPTION
    Push $0
    ${GetOptionsS} "$CMD " "${_OPTION} " $0
    Pop $0
!macroend

!endif