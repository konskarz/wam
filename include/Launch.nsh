; Uses global variable initialized by InitInstaller.nsh: $DELIMITER.

Var SectionName
Var MainExecutablePath
Var CommandLineArguments
Var AdditionalPath
Var EnvironmentVariables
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
!include ".\include\FixPathIniEntries.nsh"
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
	${ReadAndExpandIniEntry} "$SectionName" "pth" $AdditionalPath
	${ReadAndExpandIniEntry} "$SectionName" "env" $EnvironmentVariables
	${ReadAndExpandIniEntry} "$SectionName" "cwd" $WorkingDirectory
	ClearErrors
	Pop $0
FunctionEnd

Function IsRunning
	Push $0
	${GetFileName} "$MainExecutablePath" $0
	${ExecuteToLogWithStatus} '"$SYSDIR\cmd.exe" /C $SYSDIR\tasklist /FO CSV /NH /FI "IMAGENAME eq $0" | $SYSDIR\find /I "$0"' $0
	StrCmp "$0" "0" +2
		SetErrors
	Pop $0
FunctionEnd

Function IsFireAndForget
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

Function ProcessSetup
	${ReadAndExpandIniEntry} "$SectionName" "tmp" $TemporaryDirectory
	IfErrors 0 +2
		StrCpy $TemporaryDirectory "$TEMP\$SectionName"
	${DeployFiles} "$SettingsDirectory" "$TemporaryDirectory"
	${FixPathIniEntries} "$SectionName"
	${ModifyRegistry} "$SectionName"
	${ExecuteIniCommand} "$SectionName" "pre"
FunctionEnd

Function ProcessEnvironment
	StrCmp "$AdditionalPath" "" NoAdditionalPath
		${SetPath} $AdditionalPath
	NoAdditionalPath:
	StrCmp "$EnvironmentVariables" "" Done
		${LoopThroughValues} "$EnvironmentVariables" "$DELIMITER" "SetEnv"
	Done:
FunctionEnd

Function Execute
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

Function ProcessBackup
	StrCmp "$LocalRegistryKeys" "" NoLocalRegistryKeys
		${LoopThroughValues} "$LocalRegistryKeys" "$DELIMITER" "BackupReg"
	NoLocalRegistryKeys:
	StrCmp "$LocalFiles" "" NoLocalFiles
		${LoopThroughValues} "$LocalFiles" "$DELIMITER" "BackupFile"
	NoLocalFiles:
	StrCmp "$LocalDirectories" "" NoLocalDirectories
		${LoopThroughValues} "$LocalDirectories" "$DELIMITER" "BackupDir"
	NoLocalDirectories:
FunctionEnd

Function ExecuteAndWait
	StrCmp "$WorkingDirectory" "" +2
		StrCpy $OUTDIR "$WorkingDirectory"
	StrCmp "$CommandLineArguments" "" NoArguments
		DetailPrint "Parameters: $CommandLineArguments"
		ExecShellWait "" "$MainExecutablePath" "$CommandLineArguments"
		Return
	NoArguments:
	ExecShellWait "" "$MainExecutablePath"
FunctionEnd

Function ProcessTeardown
	${ExecuteIniCommand} "$SectionName" "pst"
	IfFileExists "$TemporaryDirectory" 0 +2
		RMDir /r "$TemporaryDirectory\"
FunctionEnd

Function ProcessRestore
	StrCmp "$LocalDirectories" "" NoLocalDirectories
		${LoopThroughValues} "$LocalDirectories" "$DELIMITER" "RestoreDir"
	NoLocalDirectories:
	StrCmp "$LocalFiles" "" NoLocalFiles
		${LoopThroughValues} "$LocalFiles" "$DELIMITER" "RestoreFile"
	NoLocalFiles:
	StrCmp "$LocalRegistryKeys" "" NoLocalRegistryKeys
		${LoopThroughValues} "$LocalRegistryKeys" "$DELIMITER" "RestoreReg"
	NoLocalRegistryKeys:
FunctionEnd
