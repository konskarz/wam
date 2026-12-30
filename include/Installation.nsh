Var SectionName
Var TargetPath
Var SourceFile

!include "WordFunc.nsh"
!include "FileFunc.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\ExecuteToLog.nsh"
!include ".\include\ExecuteIniCommands.nsh"
!include ".\include\FixPathIniEntries.nsh"

Function InitInstall
	Pop $SectionName ; sectionindex
	SectionGetText $SectionName $SectionName
	DetailPrint "Section: $SectionName"
	${ReadAndExpandIniEntry} "$SectionName" "trg" $TargetPath
	ClearErrors
	${ReadAndExpandIniEntry} "$SectionName" "src" $SourceFile
	IfErrors 0 Done
		DetailPrint "Source file is not specified"
		SetErrors
	Done:
FunctionEnd

!addPluginDir ".\external\Inetc"

Function DownloadSource
	IfFileExists "$SourceFile" 0 +2
		Return
	Push $0
	Push $1
	${ReadIniEntry} "$SectionName" "url" $1
	IfErrors Errors
		${GetParent} "$SourceFile" $0
		CreateDirectory "$0"
		Push /END
		Push "$SourceFile"
		Push "$1"
		${ReadIniEntry} "$SectionName" "hdr" $0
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
	${ReadIniEntry} "$SectionName" "sha" $0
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
		Call DownloadSource
		IfErrors Restore
			Call VerifySource
			IfErrors Restore
				Return ; preserve backup for rollback
		Restore:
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
	StrCmp "$TargetPath" "" NoTarget
		Call CopyRename
		IfErrors 0 +2
			Return
	NoTarget:
	${ExecuteIniCommands} "$SectionName" "ex"
	${FixPathIniEntries} "$SectionName"
FunctionEnd

Function Process7Z
	Push $0
	${ReadAndExpandIniEntry} "$SectionName" "7zz" $0
	IfErrors Done
		InitPluginsDir
		IfFileExists "$PLUGINSDIR\7z.exe" Ready
			File /oname=$PLUGINSDIR\7z.dll ".\external\7z\7z.dll"
			File /oname=$PLUGINSDIR\7z.exe ".\external\7z\7z.exe"
		Ready:
		${ExecuteToLog} '"$PLUGINSDIR\7z.exe" x "$SourceFile" -o"$0" -y'
	Done:
	Pop $0
FunctionEnd

Function ProcessINN
	Push $0
	${ReadAndExpandIniEntry} "$SectionName" "inn" $0
	IfErrors Done
		InitPluginsDir
		IfFileExists "$PLUGINSDIR\innounp.exe" Ready
			File /oname=$PLUGINSDIR\innounp.exe ".\external\innounp\innounp.exe"
		Ready:
		${ExecuteToLog} '"$PLUGINSDIR\innounp.exe" -x -b -y -c"{app}" -d"$0" "$SourceFile"'
	Done:
	Pop $0
FunctionEnd

Function ProcessMSI
	Push $0
	${ReadAndExpandIniEntry} "$SectionName" "msi" $0
	IfErrors Done
		${ExecuteToLog} '"$SYSDIR\msiexec.exe" /a "$SourceFile" /quiet /norestart TARGETDIR="$0"'
	Done:
	Pop $0
FunctionEnd

Function ProcessTAR
	Push $0
	${ReadAndExpandIniEntry} "$SectionName" "tar" $0
	IfErrors Done
		CreateDirectory "$0"
		${ExecuteToLog} '"$SYSDIR\tar.exe" -xf "$SourceFile" -C "$0"'
		RMDir "$0"
        ClearErrors
	Done:
	Pop $0
FunctionEnd

Function CopyRename
	Push $0
	Push $1
	Push $2
	StrCpy $2 0
	${ReadAndExpandIniEntry} "$SectionName" "cpf" $0
	IfErrors CopyDone
		${GetParent} "$TargetPath" $1
		CreateDirectory "$1"
		System::Call 'kernel32::CopyFile(t r0, t "$TargetPath", i 0) i .r1'
		StrCmp "$1" "0" 0 CopyDone
			StrCpy $2 1
	CopyDone:
	${ReadAndExpandIniEntry} "$SectionName" "ren" $0
	IfErrors RenameDone
		${GetParent} "$TargetPath" $1
		CreateDirectory "$1"
		Rename "$0" "$TargetPath"
		IfErrors 0 RenameDone
			StrCpy $2 1
	RenameDone:
	StrCmp "$2" "0" +2
		SetErrors
	Pop $2
	Pop $1
	Pop $0
FunctionEnd

Function ProcessCleanup
	IfFileExists "$SourceFile.unp\*.*" 0 +2
		RMDir /r "$SourceFile.unp"
	IfFileExists "$SourceFile.bak" 0 +2
		Delete "$SourceFile.bak"
FunctionEnd

Function UpdateTarget
	StrCmp "$TargetPath" "" Done
	IfFileExists "$TargetPath" 0 NoTargetPath ; probably removed by a preceding section
		IfFileExists "$TargetPath.bak\*.*" 0 +2
			RMDir /r "$TargetPath.bak"
		${DeleteAndRename} "$TargetPath" "$TargetPath.bak"
	NoTargetPath:
	Call ProcessTarget
	IfFileExists "$TargetPath" 0 Restore
		IfFileExists "$TargetPath.bak\*.*" 0 +2
			RMDir /r "$TargetPath.bak"
		IfFileExists "$TargetPath.bak" 0 +2
			Delete "$TargetPath.bak"
		Return
	Restore:
	DetailPrint "Restore: $TargetPath"
	IfFileExists "$TargetPath.bak" 0 Done
		IfFileExists "$TargetPath\*.*" 0 +2
			RMDir /r "$TargetPath"
		${DeleteAndRename} "$TargetPath.bak" "$TargetPath"
	Done:
FunctionEnd
