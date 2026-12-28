; Uses global variable initialized by InitInstaller.nsh: $DELIMITER.

Var SectionName
Var MainExecutablePath
Var InstallCommand
Var CommandLineArguments
Var AdditionalPath
Var WorkingDirectory
Var LocalFiles
Var LocalDirectories
Var LocalRegistryKeys
Var PortableSettingsDirectory
Var PermanentSettingsPath
Var TemporarySettingsPath

!include "FileFunc.nsh"
!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughIniEntries.nsh"
!include ".\include\LoopThroughValues.nsh"
!include ".\include\PortableSettings.nsh"
!include ".\include\FixPathIniEntries.nsh"
!include ".\include\ExecuteIniCommands.nsh"
!include ".\include\BackupAndRestore.nsh"
!include ".\include\Environment.nsh"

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
	${ReadAndExpandIniEntry} "$SectionName" "ins" $InstallCommand
	IfErrors +2
		Call CheckRequiredPackages
	Push $0
	${ReadOption} "/arg=" $CommandLineArguments
	${ReadAndExpandIniEntry} "$SectionName" "arg" $0
	IfErrors +2
		StrCpy $CommandLineArguments '$0 $CommandLineArguments'
	${ReadAndExpandIniEntry} "$SectionName" "pth" $AdditionalPath
	${ReadAndExpandIniEntry} "$SectionName" "cwd" $WorkingDirectory
	ClearErrors
	Pop $0
FunctionEnd

Function CheckRequiredPackages
	IfFileExists "$MainExecutablePath" MainExecutableExist
		ExecWait $InstallCommand
		Return
	MainExecutableExist:
	${LoopThroughIniEntries} "$SectionName" "rp" "CheckRequiredPackage"
FunctionEnd

Function CheckRequiredPackage ; $3 = ENTRY, $4 = INDEX
	${ExpandEnvStrPlus} "$3" $3
	IfFileExists "$3" Done
		ExecWait $InstallCommand
		StrCpy $4 0
	Done:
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
	${ReadAndExpandIniEntry} "$SectionName" "fbr" $LocalFiles
	${ReadAndExpandIniEntry} "$SectionName" "dbr" $LocalDirectories
	${ReadIniEntry} "$SectionName" "rbr" $LocalRegistryKeys
	${ReadAndExpandIniEntry} "$SectionName" "tsp" $TemporarySettingsPath
	${ReadAndExpandIniEntry} "$SectionName" "ps1" $0
	ClearErrors
	${ReadAndExpandIniEntry} "$SectionName" "psp" $PermanentSettingsPath
	IfErrors +2
		StrCpy $TemporarySettingsPath ""
	StrCmp "$LocalFiles$LocalDirectories$LocalRegistryKeys$TemporarySettingsPath$0" "" +2
		SetErrors
	Pop $0
FunctionEnd

Function ProcessSetup
	${ReadAndExpandIniEntry} "$SectionName" "psd" $PortableSettingsDirectory
	IfErrors 0 +2
		StrCpy $PortableSettingsDirectory "$TEMP\$SectionName"
	IfFileExists "$PortableSettingsDirectory" PermanentDone
		StrCmp "$PermanentSettingsPath" "" PermanentDone
			${DeployFiles} "$PermanentSettingsPath" "$PortableSettingsDirectory"
	PermanentDone:
	StrCmp "$TemporarySettingsPath" "" TemporaryDone
		${DeployFiles} "$TemporarySettingsPath" "$PortableSettingsDirectory"
	TemporaryDone:
	${FixPathIniEntries} "$SectionName"
	${ModifyRegistry} "$SectionName"
	${ExecuteIniCommands} "$SectionName" "pr"
FunctionEnd

Function ProcessEnvironment
	StrCmp "$AdditionalPath" "" NoAdditionalPath
		${SetPath} $AdditionalPath
	NoAdditionalPath:
	${SetEnvIniEntries} "$SectionName"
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
	${ExecuteIniCommands} "$SectionName" "ps"
	StrCmp "$PermanentSettingsPath" "" 0 Done
		IfFileExists "$PortableSettingsDirectory" 0 Done
			RMDir /r "$PortableSettingsDirectory\"
	Done:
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
