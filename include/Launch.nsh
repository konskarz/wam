; Uses global variable initialized by InitInstaller.nsh: $DLM.

Var IST	; installer section text, same as INI section name in InitComponents.nsh
Var TRG	; main program executable to launch
Var ARG	; command line arguments for main program executable
Var CWD ; working directory for the main program executable
Var PTH	; string to prepend to %PATH% environment variable
Var ENV	; list of environment variables to set separated by $DLM
Var LFL	; list of local files to monitor (backup, remove, restore) separated by $DLM
Var LDL	; list of local directories to monitor (backup, remove, restore) separated by $DLM
Var LRL	; list of local registry keys to monitor (backup, remove, restore) separated by $DLM
Var TMP	; temporary directory with program settings, default: $TEMP\$IST
Var PSD	; program settings directory to copy in $TMP
Var PSR	; program settings registry file(*.reg) to import
Var PRE	; command to execute after applying psd, fp#, psr
Var PST	; command to execute before removing $TMP and restoring $LFL, $LDL, $LRL

!include "WordFunc.nsh"
!include "FileFunc.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughValues.nsh"
!include ".\include\LoopThroughINIEntries.nsh"
!include ".\include\BackupAndRestore.nsh"

Function InitLaunch
	Pop $IST
	SectionGetText $IST $IST
	DetailPrint "Section: $IST"
	${ReadAndExpandIniEntry} "$IST" "trg" $TRG
	IfErrors 0 Defined
		DetailPrint "Main executable is not specified"
		SetErrors
		Return
	Defined:
	Push $0
	${ReadOption} "/arg=" $ARG
	${ReadAndExpandIniEntry} "$IST" "arg" $0
	IfErrors +2
		StrCpy $ARG '$0 $ARG'
	${ReadAndExpandIniEntry} "$IST" "ins" $0
	IfErrors NoIns
		IfFileExists "$TRG" +2
			ExecWait $0
	NoIns:
	${ReadAndExpandIniEntry} "$IST" "pth" $PTH
	IfErrors +2
		Call SetPath
	${ReadAndExpandIniEntry} "$IST" "env" $ENV
	IfErrors NoEnv
		${LoopThroughValues} "$ENV" "$DLM" "SetEnv"
	NoEnv:
	${ReadAndExpandIniEntry} "$IST" "cwd" $CWD
	Pop $0
	ClearErrors
FunctionEnd

Function SetPath
	Push $0 ; buffer
	Push $1 ; path
	ReadEnvStr $1 "PATH"
	StrCpy $1 "$PTH;$1"
	System::Call 'KERNEL32::SetEnvironmentVariable(t "PATH", t "$1")i.r0'
	StrCmp $0 0 0 +2
		DetailPrint "Error setting PATH variable"
	Pop $1
	Pop $0
FunctionEnd

Function SetEnv ; $3 = statement
	Push $0 ; buffer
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

Function IsRunning
	Push $R0
	${GetFileName} "$TRG" $R0
	DetailPrint "Find process: $R0"
	nsExec::ExecToLog '"$SYSDIR\cmd.exe" /C $SYSDIR\tasklist /FO CSV /NH /FI "IMAGENAME eq $R0" | $SYSDIR\find /I "$R0"'
	Pop $R0
	ClearErrors
	StrCmp "$R0" "0" Done
		DetailPrint "Status: $R0"
		SetErrors
	Done:
	Pop $R0
FunctionEnd

Function IsSimple
	${ReadAndExpandIniEntry} "$IST" "lfl" $LFL
	${ReadAndExpandIniEntry} "$IST" "ldl" $LDL
	${ReadIniEntry} "$IST" "lrl" $LRL
	${ReadAndExpandIniEntry} "$IST" "psd" $PSD
	${ReadAndExpandIniEntry} "$IST" "pst" $PST
	ClearErrors
	StrCmp "$LFL$LDL$LRL$PSD$PST" "" +2
		SetErrors
FunctionEnd

Function ExecuteAndContinue
	StrCmp "$CWD" "" +2
		StrCpy $OUTDIR "$CWD"
	StrCmp "$ARG" "" NoArg
		DetailPrint "Parameters: $ARG"
		ExecShell "" "$TRG" "$ARG"
		IfErrors 0 +2
			Exec '"$TRG" $ARG'
		Return
	NoArg:
	ExecShell "" "$TRG"
	IfErrors 0 +2
		Exec '"$TRG"'
FunctionEnd

Function ProcessSetup
	${ReadAndExpandIniEntry} "$IST" "tmp" $TMP
	IfErrors 0 +2
		StrCpy $TMP "$TEMP\$IST"
	IfFileExists "$TMP" +2
		Call CopySettings
	Call FixSettings
	Call ImportSettings
	${ReadAndExpandIniEntry} "$IST" "pre" $PRE
	IfErrors Done
		Push '$PRE'
		Call ExecuteToLog
	Done:
FunctionEnd

Function CopySettings
	StrCmp "$PSD" "" +2
		IfFileExists "$PSD" +2
			Return
	CreateDirectory "$TMP"
	CopyFiles /SILENT "$PSD\*.*" "$TMP"
	${Locate} "$TMP" "/L=F" "FixFileAttr"
FunctionEnd

Function FixFileAttr ; $R9 = file
	SetFileAttributes $R9 0
	Push $0
FunctionEnd

!addPluginDir ".\external\NewTextReplace"
!include ".\include\FixPath.nsh"

Function FixSettings
	${LoopThroughINIEntries} "$IST" "fp" "FixPathEntry"
	newtextreplace::_Unload
FunctionEnd

Function FixPathEntry ; $3 = ENTRY, $4 = INDEX
	DetailPrint "Fix Path $4: $3"
	${FixPath} "$3" "$DLM" "ExpandEnvStrPlus"
FunctionEnd

Function ImportSettings
	${ReadAndExpandIniEntry} "$IST" "psr" $PSR
	IfErrors +2
		IfFileExists "$PSR" +2
			Return
	Push '"$SYSDIR\reg.exe" import "$PSR"'
	Call ExecuteToLog
FunctionEnd

Function ProcessBackup
	StrCmp "$LRL" "" NoLrl
		${LoopThroughValues} "$LRL" "$DLM" "BackupReg"
	NoLrl:
	StrCmp "$LFL" "" NoLfl
		${LoopThroughValues} "$LFL" "$DLM" "BackupFile"
	NoLfl:
	StrCmp "$LDL" "" NoLdl
		${LoopThroughValues} "$LDL" "$DLM" "BackupDir"
	NoLdl:
FunctionEnd

Function ExecuteAndWait
	StrCmp "$CWD" "" +2
		StrCpy $OUTDIR "$CWD"
	StrCmp "$ARG" "" NoArg
		ExecShellWait "" "$TRG" "$ARG"
		Return
	NoArg:
	ExecShellWait "" "$TRG"
FunctionEnd

Function ProcessRemove
	StrCmp "$PST" "" NoPst
		Push '$PST'
		Call ExecuteToLog
	NoPst:
	IfFileExists "$TMP" 0 +2
		RMDir /r "$TMP\"
FunctionEnd

Function ProcessRestore
	StrCmp "$LDL" "" NoLdl
		${LoopThroughValues} "$LDL" "$DLM" "RestoreDir"
	NoLdl:
	StrCmp "$LFL" "" NoLfl
		${LoopThroughValues} "$LFL" "$DLM" "RestoreFile"
	NoLfl:
	StrCmp "$LRL" "" NoLrl
		${LoopThroughValues} "$LRL" "$DLM" "RestoreReg"
	NoLrl:
FunctionEnd
