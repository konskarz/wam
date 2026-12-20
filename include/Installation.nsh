Var InstallerSectionText	; installer section text, same as INI section name in InitComponents.nsh
Var SRC	; installation source file

!include "WordFunc.nsh"
!include "FileFunc.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughINIEntries.nsh"

Function InitInstall
	Pop $InstallerSectionText										; sectionindex
	SectionGetText $InstallerSectionText $InstallerSectionText
	DetailPrint "Section: $InstallerSectionText"
	${ReadAndExpandINIEntry} "$InstallerSectionText" "src" $SRC
	IfErrors 0 +3									; no/blank src property
		DetailPrint "Source file is not specified"
		SetErrors
FunctionEnd

!addPluginDir ".\external\Inetc"

Function ProcessSource
	IfFileExists "$SRC" 0 +2
		Return
	Push $0											; directory/header/status
	Push $1											; download url
	${ReadINIEntry} "$InstallerSectionText" "url" $1
	IfErrors Errors									; no/blank url property
		${GetParent} "$SRC" $0
		IfFileExists "$0" +2
			CreateDirectory "$0"
		Push /END
		Push "$SRC"
		Push "$1"
		${ReadINIEntry} "$InstallerSectionText" "hdr" $0
		IfErrors ProcessDownload
			${WordReplace} "$0" "\r\n" "$\r$\n" "+" $0
			Push "$0"
			Push /HEADER
		ProcessDownload:
		Push /NOCOOKIES
		DetailPrint "Download: $1 to $SRC"
		inetc::get
		Pop $0
		StrCmp $0 "OK" Done
			DetailPrint "Status: $0"
	Errors:
	SetErrors
	Done:
	Pop $1
	Pop $0
FunctionEnd

!define ProcessDelRen '!insertmacro ProcessDelRen'

!macro ProcessDelRen _SRC _DST
	IfFileExists "${_DST}" 0 +2
		Delete "${_DST}"							; old/corrupted
	IfFileExists "${_SRC}" 0 +2
		Rename "${_SRC}" "${_DST}"
!macroend

Function UpdateSource
	${ProcessDelRen} "$SRC" "$SRC.bak"
	IfErrors Errors									; old src file in use
		Call ProcessSource
		IfErrors +2
			Return									; do not delete backup
		IfFileExists "$SRC.bak" 0 Errors
			${ProcessDelRen} "$SRC.bak" "$SRC"
	Errors:
	SetErrors
FunctionEnd

Function ProcessTarget
	Call ProcessExtract
	Call ProcessRename
	Call ProcessExecute
	Call ProcessCleanup
FunctionEnd

Function ProcessExtract
	Push $0											; directory/status
	${ReadAndExpandINIEntry} "$InstallerSectionText" "unz" $0
	IfErrors Done									; no/blank unz property
		InitPluginsDir
		IfFileExists "$PLUGINSDIR\7za.exe" +2
			File /oname=$PLUGINSDIR\7za.exe ".\external\7za\7za.exe"
		nsExec::ExecToLog '"$PLUGINSDIR\7za.exe" x "$SRC" -o"$0" -y'
		Pop $0
		StrCmp $0 "0" Done
			DetailPrint "Status: $0"
			SetErrors
	Done:
	Pop $0
FunctionEnd

Function ProcessRename
	Push $0											; parent item
	Push $1											; item to rename
	${ReadAndExpandINIEntry} "$InstallerSectionText" "ren" $1
	IfErrors Done									; no/blank ren property
		IfFileExists "$1" 0 Done
			${GetParent} "$1" $0
			Rename "$1" "$0\$InstallerSectionText"
	Done:
	Pop $1
	Pop $0
FunctionEnd

Function ProcessExecute
	${LoopThroughINIEntries} "$InstallerSectionText" "ex" "ExecuteEntry"
FunctionEnd

Function ExecuteEntry ; $3 = ENTRY, $4 = INDEX
	${ExpandEnvStrPlus} "$3" $3
	DetailPrint "Execute $4: $3"
	nsExec::ExecToLog '$3'
	Pop $3
	StrCmp $3 0 Done
		DetailPrint "Status: $3"
		SetErrors
	Done:
FunctionEnd

Function ProcessCleanup
	IfErrors 0 +3
		SetErrors
		Return
	IfFileExists "$SRC.unp\*.*" 0 +2
		RMDir /r "$SRC.unp"
	IfFileExists "$SRC.bak" 0 +2
		Delete "$SRC.bak"
FunctionEnd

Function UpdateTarget
	Push $0							; directory or file to update
	${ReadAndExpandINIEntry} "$InstallerSectionText" "upd" $0
	IfErrors 0 +3
		Pop $0
		Return
	IfFileExists "$0" 0 BakDone
		IfFileExists "$0.bak\*.*" 0 +2
			RMDir /r "$0.bak"
		${ProcessDelRen} "$0" "$0.bak"
	BakDone:
	ClearErrors
	Exch $0
	Call ProcessTarget
	Exch $0
	IfErrors Errors
		IfFileExists "$0.bak\*.*" 0 +2
			RMDir /r "$0.bak"
		IfFileExists "$0.bak" 0 +2
			Delete "$0.bak"
		Pop $0
		Return
	Errors:
	DetailPrint "Restore: $0"
	IfFileExists "$0.bak" 0 ResDone
		IfFileExists "$0\*.*" 0 +2
			RMDir /r "$0"
		${ProcessDelRen} "$0.bak" "$0"
	ResDone:
	SetErrors
	Pop $0
FunctionEnd
