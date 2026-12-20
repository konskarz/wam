!ifndef BACKUPANDRESTORE_INCLUDED
!define BACKUPANDRESTORE_INCLUDED

!define REG "$SYSDIR\reg.exe"
!include "WordFunc.nsh"
!include ".\include\ExecuteToLog.nsh"

Function BackupReg ; $3 = registry key, $4 = INDEX
	Push $0 ; rootkey
	Push $1 ; subkey
	Push '"${REG}" query "$3"'
	Call ExecuteToLog
	IfErrors Done
		${WordFind} "$3" "\" "+01" $0
		${WordFind} "$3" "\" "-01" $1
		Push '"${REG}" export "$3" "$TEMP\$0_$1_$4.reg"'
		Call ExecuteToLog
	Done:
	Pop $1
	Pop $0
FunctionEnd

Function RestoreReg ; $3 = registry key, $4 = INDEX
	Push $0 ; rootkey
	Push $1 ; subkey
	Push '"${REG}" query "$3"'
	Call ExecuteToLog
	IfErrors Done
		Push '"${REG}" delete "$3" /f'
		Call ExecuteToLog
		${WordFind} "$3" "\" "+01" $0
		${WordFind} "$3" "\" "-01" $1
		IfFileExists "$TEMP\$0_$1_$4.reg" +1 Done
			Push '"${REG}" import "$TEMP\$0_$1_$4.reg"'
			Call ExecuteToLog
			Delete /REBOOTOK "$TEMP\$0_$1_$4.reg"
	Done:
	Pop $1
	Pop $0
FunctionEnd

Function BackupFile ; $3 = file path, $4 = INDEX
	IfFileExists "$3" 0 +2
		Rename "$3" "$3-Backup"
FunctionEnd

Function RestoreFile ; $3 = file path, $4 = INDEX
	IfFileExists "$3" 0 +2
		Delete /REBOOTOK "$3"
	IfFileExists "$3-Backup" 0 +2
		Rename "$3-Backup" "$3"
FunctionEnd

Function BackupDir ; $3 = directory path, $4 = INDEX
	IfFileExists "$3" 0 +2
		Rename "$3" "$3-Backup"
FunctionEnd

Function RestoreDir ; $3 = directory path, $4 = INDEX
	IfFileExists "$3" 0 +2
		RMDir "/r" "$3"
	IfFileExists "$3-Backup" 0 +2
		Rename "$3-Backup" "$3"
FunctionEnd

!endif