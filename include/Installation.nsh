Var SectionName
Var SourceFile

!include "WordFunc.nsh"
!include "FileFunc.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughINIEntries.nsh"
!include ".\include\ExecuteToLog.nsh"
!include ".\include\FixPathINIEntries.nsh"

Function InitInstall
	Pop $SectionName ; sectionindex
	SectionGetText $SectionName $SectionName
	DetailPrint "Section: $SectionName"
	${ReadAndExpandINIEntry} "$SectionName" "src" $SourceFile
	IfErrors 0 Done
		DetailPrint "Source file is not specified"
		SetErrors
	Done:
FunctionEnd

Function ProcessSource
	Call DownloadSource
	IfErrors Errors
		Call VerifySource
		Return
	Errors:
	SetErrors
FunctionEnd

!addPluginDir ".\external\Inetc"

Function DownloadSource
	IfFileExists "$SourceFile" 0 +2
		Return
	Push $0
	Push $1
	${ReadINIEntry} "$SectionName" "url" $1
	IfErrors Errors
		${GetParent} "$SourceFile" $0
		CreateDirectory "$0"
		Push /END
		Push "$SourceFile"
		Push "$1"
		${ReadINIEntry} "$SectionName" "hdr" $0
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

!addPluginDir ".\external\filecheck"

Function VerifySource
	Push $0
	Push $1
	Push $2
	Push $3
	StrCpy $0 "Not specified"
	StrCpy $1 "Not specified"
	StrCpy $2 "Not specified"
	StrCpy $3 "Not calculated"
	${ReadINIEntry} "$SectionName" "sha" $0
	IfErrors Done
		${WordFind} "$0" ":" "+01" $1
		${WordFind} "$0" ":" "+02}*" $2
		StrCmp "$1" "" Errors
		StrCmp "$2" "" Errors
			filecheck::calcFileHash "$SourceFile" $1
			Pop $3
			StrCmp "$3" "$2" Done
		Errors:
		DetailPrint "Source verification: $SourceFile"
		DetailPrint "Specification: $0"
		DetailPrint "Algorithm: $1"
		DetailPrint "Expected: $2"
		DetailPrint "Actual: $3"
		SetErrors
	Done:
	Pop $3
	Pop $2
	Pop $1
	Pop $0
FunctionEnd

!define DeleteAndRename '!insertmacro DeleteAndRename'

!macro DeleteAndRename _SOURCE _DESTINATION
	IfFileExists "${_DESTINATION}" 0 +2
		Delete "${_DESTINATION}"
	IfFileExists "${_SOURCE}" 0 +2
		Rename "${_SOURCE}" "${_DESTINATION}"
!macroend

Function UpdateSource
	${DeleteAndRename} "$SourceFile" "$SourceFile.bak"
	IfErrors Errors
		Call ProcessSource
		IfErrors +2
			Return ; preserve backup for rollback
		IfFileExists "$SourceFile.bak" 0 Errors
			${DeleteAndRename} "$SourceFile.bak" "$SourceFile"
	Errors:
	SetErrors
FunctionEnd

Function ProcessTarget
	Call Process7Z
	Call ProcessINN
	Call ProcessMSI
	Call ProcessTAR
	Call ProcessRename
	Call ProcessExecute
	${FixPathINIEntries} "$SectionName"
	Call ProcessCleanup
FunctionEnd

Function Process7Z
	Push $0
	${ReadAndExpandINIEntry} "$SectionName" "7zz" $0
	IfErrors Done
		InitPluginsDir
		IfFileExists "$PLUGINSDIR\7z.exe" Ready
			File /oname=$PLUGINSDIR\7z.dll ".\external\7z\7z.dll"
			File /oname=$PLUGINSDIR\7z.exe ".\external\7z\7z.exe"
		Ready:
		nsExec::ExecToLog '"$PLUGINSDIR\7z.exe" x "$SourceFile" -o"$0" -y'
		Pop $0
		StrCmp $0 "0" Done
			DetailPrint "Status: $0"
			SetErrors
	Done:
	Pop $0
FunctionEnd

Function ProcessINN
	Push $0
	${ReadAndExpandINIEntry} "$SectionName" "inn" $0
	IfErrors Done
		InitPluginsDir
		IfFileExists "$PLUGINSDIR\innounp.exe" Ready
			File /oname=$PLUGINSDIR\innounp.exe ".\external\innounp\innounp.exe"
		Ready:
		nsExec::ExecToLog '"$PLUGINSDIR\innounp.exe" -x -b -y -c"{app}" -d"$0" "$SourceFile"'
		Pop $0
		StrCmp $0 "0" Done
			DetailPrint "Status: $0"
			SetErrors
	Done:
	Pop $0
FunctionEnd

Function ProcessMSI
	Push $0
	${ReadAndExpandINIEntry} "$SectionName" "msi" $0
	IfErrors Done
		nsExec::ExecToLog '"$SYSDIR\msiexec.exe" /a "$SourceFile" /qn TARGETDIR="$0"'
		Pop $0
		StrCmp $0 "0" Done
			DetailPrint "Status: $0"
			SetErrors
	Done:
	Pop $0
FunctionEnd

Function ProcessTAR
    Push $0
    ${ReadAndExpandINIEntry} "$SectionName" "tar" $0
    IfErrors Done
        CreateDirectory "$0"
        nsExec::ExecToLog '"$SYSDIR\tar.exe" -xf "$SourceFile" -C "$0"'
        Pop $0
        StrCmp $0 "0" Done
            DetailPrint "Status: $0"
            SetErrors
    Done:
    Pop $0
FunctionEnd

Function ProcessRename
	Push $0
	Push $1
	${ReadAndExpandINIEntry} "$SectionName" "ren" $1
	IfErrors Done
		IfFileExists "$1" 0 Done
			${GetParent} "$1" $0
			Rename "$1" "$0\$SectionName"
	Done:
	Pop $1
	Pop $0
FunctionEnd

Function ProcessExecute
	${LoopThroughINIEntries} "$SectionName" "ex" "ExecuteEntry"
FunctionEnd

Function ExecuteEntry ; $3 = ENTRY, $4 = INDEX
	${ExpandEnvStrPlus} "$3" $3
	Push "$3"
	Call ExecuteToLog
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
	Push $0
	${ReadAndExpandINIEntry} "$SectionName" "upd" $0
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
