!ifndef BACKUPANDRESTORE_INCLUDED
!define BACKUPANDRESTORE_INCLUDED

!define REG "$SYSDIR\reg.exe"
!include "WordFunc.nsh"
!include ".\include\ExecuteToLog.nsh"

Function BackupReg ; $3 = REGKEY, $4 = INDEX
	Push $0
	Push $1
	${ExecuteToLogWithStatus} '"${REG}" query "$3"' $0
	StrCmp "$0" "0" 0 Done
		${WordFind} "$3" "\" "+01" $0
		${WordFind} "$3" "\" "-01" $1
		${ExecuteToLog} '"${REG}" export "$3" "$TEMP\$0_$1_$4.reg"'
	Done:
	Pop $1
	Pop $0
FunctionEnd

Function RestoreReg ; $3 = REGKEY, $4 = INDEX
	Push $0
	Push $1
	${ExecuteToLogWithStatus} '"${REG}" query "$3"' $0
	StrCmp "$0" "0" 0 Done
		${ExecuteToLog} '"${REG}" delete "$3" /f'
		${WordFind} "$3" "\" "+01" $0
		${WordFind} "$3" "\" "-01" $1
		IfFileExists "$TEMP\$0_$1_$4.reg" 0 Done
			${ExecuteToLog} '"${REG}" import "$TEMP\$0_$1_$4.reg"'
			Delete /REBOOTOK "$TEMP\$0_$1_$4.reg"
	Done:
	Pop $1
	Pop $0
FunctionEnd

Function BackupFile ; $3 = FILE, $4 = INDEX
	IfFileExists "$3" 0 +2
		Rename "$3" "$3-Backup"
FunctionEnd

Function RestoreFile ; $3 = FILE, $4 = INDEX
	IfFileExists "$3" 0 +2
		Delete /REBOOTOK "$3"
	IfFileExists "$3-Backup" 0 +2
		Rename "$3-Backup" "$3"
FunctionEnd

Function BackupDir ; $3 = DIRECTORY, $4 = INDEX
	IfFileExists "$3" 0 +2
		Rename "$3" "$3-Backup"
FunctionEnd

Function RestoreDir ; $3 = DIRECTORY, $4 = INDEX
	IfFileExists "$3" 0 +2
		RMDir "/r" "$3"
	IfFileExists "$3-Backup" 0 +2
		Rename "$3-Backup" "$3"
FunctionEnd

!endif