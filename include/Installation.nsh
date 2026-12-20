Var InstallerSectionText
Var SourceFile

!include "WordFunc.nsh"
!include "FileFunc.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughINIEntries.nsh"

Function InitInstall
	Pop $InstallerSectionText ; sectionindex
	SectionGetText $InstallerSectionText $InstallerSectionText
	DetailPrint "Section: $InstallerSectionText"
	${ReadAndExpandINIEntry} "$InstallerSectionText" "src" $SourceFile
	IfErrors 0 Done
		DetailPrint "Source file is not specified"
		SetErrors
	Done:
FunctionEnd

!addPluginDir ".\external\Inetc"

Function ProcessSource
	IfFileExists "$SourceFile" 0 +2
		Return
	Push $0 ; directory/header/status
	Push $1 ; download url
	${ReadINIEntry} "$InstallerSectionText" "url" $1
	IfErrors Errors
		${GetParent} "$SourceFile" $0
		IfFileExists "$0" +2
			CreateDirectory "$0"
		Push /END
		Push "$SourceFile"
		Push "$1"
		${ReadINIEntry} "$InstallerSectionText" "hdr" $0
		IfErrors Download
			${WordReplace} "$0" "\r\n" "$\r$\n" "+" $0
			Push "$0"
			Push /HEADER
		Download:
		Push /NOCOOKIES
		DetailPrint "Download: $1 to $SourceFile"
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

!define DeleteAndRename '!insertmacro DeleteAndRename'

!macro DeleteAndRename _SOURCE _DESTINATION
	IfFileExists "${_DESTINATION}" 0 +2
		Delete "${_DESTINATION}" ; existing (possibly corrupted) destination file
	IfFileExists "${_SOURCE}" 0 +2
		Rename "${_SOURCE}" "${_DESTINATION}"
!macroend

Function UpdateSource
	${DeleteAndRename} "$SourceFile" "$SourceFile.bak"
	IfErrors Errors ; old source file is still in use
		Call ProcessSource
		IfErrors +2
			Return ; preserve backup for rollback
		IfFileExists "$SourceFile.bak" 0 Errors
			${DeleteAndRename} "$SourceFile.bak" "$SourceFile"
	Errors:
	SetErrors
FunctionEnd

Function ProcessTarget
	Call Process7ZA
	Call ProcessMSI
	Call ProcessRename
	Call ProcessExecute
	Call ProcessCleanup
FunctionEnd

Function Process7ZA
	Push $0 ; directory/status
	${ReadAndExpandINIEntry} "$InstallerSectionText" "7za" $0
	IfErrors Done
		InitPluginsDir
		IfFileExists "$PLUGINSDIR\7za.exe" +2
			File /oname=$PLUGINSDIR\7za.exe ".\external\7za\7za.exe"
		nsExec::ExecToLog '"$PLUGINSDIR\7za.exe" x "$SourceFile" -o"$0" -y'
		Pop $0
		StrCmp $0 "0" Done
			DetailPrint "Status: $0"
			SetErrors
	Done:
	Pop $0
FunctionEnd

Function ProcessMSI
	Push $0 ; directory/status
	${ReadAndExpandINIEntry} "$InstallerSectionText" "msi" $0
	IfErrors Done
		nsExec::ExecToLog '"$SYSDIR\msiexec.exe" /a "$SourceFile" /qn TARGETDIR="$0"'
		Pop $0
		StrCmp $0 "0" Done
			DetailPrint "Status: $0"
			SetErrors
	Done:
	Pop $0
FunctionEnd

Function ProcessRename
	Push $0 ; parent item
	Push $1 ; item to rename
	${ReadAndExpandINIEntry} "$InstallerSectionText" "ren" $1
	IfErrors Done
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
	IfErrors 0 NoErrors
		SetErrors
		Return
	NoErrors:
	IfFileExists "$SourceFile.unp\*.*" 0 +2
		RMDir /r "$SourceFile.unp"
	IfFileExists "$SourceFile.bak" 0 +2
		Delete "$SourceFile.bak"
FunctionEnd

Function UpdateTarget
	Push $0 ; directory or file to update
	${ReadAndExpandINIEntry} "$InstallerSectionText" "upd" $0
	IfErrors 0 UpdateSpecified
		Pop $0
		Return
	UpdateSpecified:
	IfFileExists "$0" 0 BackupDone
		IfFileExists "$0.bak\*.*" 0 +2
			RMDir /r "$0.bak"
		${DeleteAndRename} "$0" "$0.bak"
	BackupDone:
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
	IfFileExists "$0.bak" 0 RestoreDone
		IfFileExists "$0\*.*" 0 +2
			RMDir /r "$0"
		${DeleteAndRename} "$0.bak" "$0"
	RestoreDone:
	SetErrors
	Pop $0
FunctionEnd
