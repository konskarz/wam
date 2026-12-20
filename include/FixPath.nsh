!ifndef FIXPATH_INCLUDED
!define FIXPATH_INCLUDED

!include "WordFunc.nsh"

!define FixPath '!insertmacro FixPath'

!macro FixPath _ENTRY _DELIMITER _FUNCTION
	Push $0
	Push "${_ENTRY}"
	Push "${_DELIMITER}"
	GetFunctionAddress $0 "${_FUNCTION}"
	Push $0
	Exch 2
	Call FixPath
	Pop $0
!macroend

Function FixPath
	ClearErrors
	Exch $0 ; _ENTRY
	Exch
	Exch $1 ; _DELIMITER
	Exch
	Exch 2
	Exch $2 ; _FUNCTION
	Exch 2
	Push $3 ; SEARCH_IN_FILE
	Push $4 ; SEARCH_TEXT
	Push $5 ; REPLACEMENT
	Push $6 ; FILE_SEPARATOR

	${WordFind} $0 $1 "+3" $3
	IfErrors Done
		Push $3
		Call $2
		Pop $3
		IfFileExists "$3" 0 Done
			${WordFind} $0 $1 "+1" $4
			IfErrors Done
				Call GetReplacement
				IfErrors Done
					${WordFind} $0 $1 "+2" $6
					IfErrors Done
						Call FixSeparator
						DetailPrint "Replace: $4$6 with $5$6 in $3"
						newtextreplace::_ReplaceInFile /NOUNLOAD "$3" "$3" "$4$6" "$5$6" "/S=1 /C=0 /AO=1"
						Pop $0
	Done:
	Pop $6
	Pop $5
	Pop $4
	Pop $3
	Pop $2
	Pop $1
	Pop $0
FunctionEnd

Function GetReplacement ; $2=FUNCTION, $4=SEARCH_TEXT, $5=REPLACEMENT
	Push $4
	Call $2
	Pop $5
	StrCmp "$4" "$5" +2
		Return
	SetErrors
FunctionEnd

Function FixSeparator ; $5=REPLACEMENT, $6=FILE_SEPARATOR
	StrCmp "$6" "\\" Fix
		StrCmp "$6" "/" Fix
			Return
	Fix:
	${WordReplace} "$5" "\" "$6" "+" "$5"
FunctionEnd

!endif