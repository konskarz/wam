; Uses global variable initialized by InitInstaller.nsh: $DLM.

Var SectionName
Var MainExecutablePath
Var CommandLineArguments
Var WorkingDirectory
Var LocalFiles
Var LocalDirectories
Var LocalRegistryKeys
Var TemporaryDirectory
Var SettingsDirectory

!include "FileFunc.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughValues.nsh"
!include ".\include\Environment.nsh"
!include ".\include\PortableSettings.nsh"
!include ".\include\ExecuteIniCommand.nsh"
!include ".\include\BackupAndRestore.nsh"

Function InitLaunch
	Pop $SectionName
	SectionGetText $SectionName $SectionName
	DetailPrint "Section: $SectionName"
	${ReadAndExpandIniEntry} "$SectionName" "trg" $MainExecutablePath
	IfErrors 0 MainExecutableSpecified
		DetailPrint "Main executable is not specified"
		SetErrors
		Return
	MainExecutableSpecified:
	Push $0
	${ReadOption} "/arg=" $CommandLineArguments
	${ReadAndExpandIniEntry} "$SectionName" "arg" $0
	IfErrors +2
		StrCpy $CommandLineArguments '$0 $CommandLineArguments'
	${ReadAndExpandIniEntry} "$SectionName" "ins" $0
	IfErrors NoInstallCommand
		IfFileExists "$MainExecutablePath" +2
			ExecWait $0
	NoInstallCommand:
	${ReadAndExpandIniEntry} "$SectionName" "pth" $0
	IfErrors NoAdditionalPath
		${SetPath} $0
	NoAdditionalPath:
	${ReadAndExpandIniEntry} "$SectionName" "env" $0
	IfErrors NoEnvironmentVariables
		${LoopThroughValues} "$0" "$DLM" "SetEnv"
	NoEnvironmentVariables:
	${ReadAndExpandIniEntry} "$SectionName" "cwd" $WorkingDirectory
	ClearErrors
	Pop $0
FunctionEnd

Function IsRunning
	Push $R0
	${GetFileName} "$MainExecutablePath" $R0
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
	Push $0
	${ReadAndExpandIniEntry} "$SectionName" "lfl" $LocalFiles
	${ReadAndExpandIniEntry} "$SectionName" "ldl" $LocalDirectories
	${ReadIniEntry} "$SectionName" "lrl" $LocalRegistryKeys
	${ReadAndExpandIniEntry} "$SectionName" "psd" $SettingsDirectory
	${ReadAndExpandIniEntry} "$SectionName" "pst" $0
	ClearErrors
	StrCmp "$LocalFiles$LocalDirectories$LocalRegistryKeys$SettingsDirectory$0" "" +2
		SetErrors
	Pop $0
FunctionEnd

Function ExecuteAndContinue
	StrCmp "$WorkingDirectory" "" +2
		StrCpy $OUTDIR "$WorkingDirectory"
	StrCmp "$CommandLineArguments" "" NoArguments
		DetailPrint "Parameters: $CommandLineArguments"
		ExecShell "" "$MainExecutablePath" "$CommandLineArguments"
		IfErrors 0 +2
			Exec '"$MainExecutablePath" $CommandLineArguments'
		Return
	NoArguments:
	ExecShell "" "$MainExecutablePath"
	IfErrors 0 +2
		Exec '"$MainExecutablePath"'
FunctionEnd

Function ProcessSetup
	${ReadAndExpandIniEntry} "$SectionName" "tmp" $TemporaryDirectory
	IfErrors 0 +2
		StrCpy $TemporaryDirectory "$TEMP\$SectionName"
	${CopySettings} "$SettingsDirectory" "$TemporaryDirectory"
	${FixSettings} "$SectionName"
	${ImportSettings} "$SectionName"
	${ExecuteIniCommand} "$SectionName" "pre"
FunctionEnd

Function ProcessBackup
	StrCmp "$LocalRegistryKeys" "" NoLocalRegistryKeys
		${LoopThroughValues} "$LocalRegistryKeys" "$DLM" "BackupReg"
	NoLocalRegistryKeys:
	StrCmp "$LocalFiles" "" NoLocalFiles
		${LoopThroughValues} "$LocalFiles" "$DLM" "BackupFile"
	NoLocalFiles:
	StrCmp "$LocalDirectories" "" NoLocalDirectories
		${LoopThroughValues} "$LocalDirectories" "$DLM" "BackupDir"
	NoLocalDirectories:
FunctionEnd

Function ExecuteAndWait
	StrCmp "$WorkingDirectory" "" +2
		StrCpy $OUTDIR "$WorkingDirectory"
	StrCmp "$CommandLineArguments" "" NoArguments
		ExecShellWait "" "$MainExecutablePath" "$CommandLineArguments"
		Return
	NoArguments:
	ExecShellWait "" "$MainExecutablePath"
FunctionEnd

Function ProcessRemove
	${ExecuteIniCommand} "$SectionName" "pst"
	IfFileExists "$TemporaryDirectory" 0 +2
		RMDir /r "$TemporaryDirectory\"
FunctionEnd

Function ProcessRestore
	StrCmp "$LocalDirectories" "" NoLocalDirectories
		${LoopThroughValues} "$LocalDirectories" "$DLM" "RestoreDir"
	NoLocalDirectories:
	StrCmp "$LocalFiles" "" NoLocalFiles
		${LoopThroughValues} "$LocalFiles" "$DLM" "RestoreFile"
	NoLocalFiles:
	StrCmp "$LocalRegistryKeys" "" NoLocalRegistryKeys
		${LoopThroughValues} "$LocalRegistryKeys" "$DLM" "RestoreReg"
	NoLocalRegistryKeys:
FunctionEnd
