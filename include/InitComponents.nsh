; Uses global variables initialized by InitInstaller.nsh: $EXENAME, $DELIMITER.

Var SectionSelectionMode
Var MultiSelectionMode
Var CurrentSectionIndex
Var SelectedSectionIndex
Var AutoRun
Var PreSelect
Var IniSectionName
Var ExistingTargetSectionFlags
Var SelectableSectionIndices
Var NextInstallButton

; 1000 hidden sections become runtime components, each passing its index to Install.
!include ".\include\InstallerSections.nsh"

!include ".\include\ConfigurationAccess.nsh"
!include ".\include\LoopThroughValues.nsh"
!include "Sections.nsh"

!define MISSING_TARGETS "missing"
!define EXISTING_TARGETS "existing"
!define SKIP_TARGET_CHECK "skip"
!define MULTIPLE_SELECTION true
!define SINGLE_SELECTION false

!define InitComponents '!insertmacro InitComponents'

!macro InitComponents _SectionSelectionMode _MultiSelectionMode
	StrCpy $SectionSelectionMode ${_SectionSelectionMode}
	StrCpy $MultiSelectionMode ${_MultiSelectionMode}
	StrCpy $CurrentSectionIndex 0
	StrCpy $SelectedSectionIndex -1
	Call InitComponents
!macroend

Function InitComponents
	${ReadIniEntry} "$EXENAME" "autorun" $AutoRun
	${ReadIniEntry} "$EXENAME" "preselect" $PreSelect
	ClearErrors
	${ReadOption} "/A=" $AutoRun
	${ReadOption} "/P=" $PreSelect
	StrCmp "$AutoRun" "" ManualSelection
		SetAutoClose true
		${LoopThroughValues} "$AutoRun" "$DELIMITER" "AutoSelect"
		Return
	ManualSelection:
	${LoopThroughIniSections} "ManualSelect"
FunctionEnd

Function AutoSelect ; $3 = INI section name
	StrCpy $IniSectionName "$3"
	Call AutoFlags
	Call InitSection
	StrCmp "$MultiSelectionMode" "${MULTIPLE_SELECTION}" MultipleSelection
		StrCpy $0 $3 ; stop LoopThroughValues
		Return
	MultipleSelection:
	IntOp $CurrentSectionIndex $CurrentSectionIndex + 1
FunctionEnd

Function ManualSelect ; $9 = INI section name
	StrCpy $IniSectionName "$9"
	StrCmp "$IniSectionName" "$EXENAME" Done
		Call ManualFlags
		StrCmp "$PreSelect" "" NoPreSelect
			${LoopThroughValues} "$PreSelect" "$DELIMITER" "PreSelectSection"
		NoPreSelect:
		Call InitSection
		Call CheckSelectable
	Done:
	IntOp $CurrentSectionIndex $CurrentSectionIndex + 1
	Push $0
FunctionEnd

Function AutoFlags
	StrCmp "$SectionSelectionMode" "${SKIP_TARGET_CHECK}" 0 NoSkipTarget
		SectionSetFlags $CurrentSectionIndex ${SF_SELECTED}
		Return
	NoSkipTarget:
	StrCmp "$SectionSelectionMode" "${MISSING_TARGETS}" 0 NoMissingTargets
		StrCpy "$ExistingTargetSectionFlags" ${SF_RO}
		SectionSetFlags $CurrentSectionIndex ${SF_SELECTED}
		Return
	NoMissingTargets:
	StrCmp "$SectionSelectionMode" "${EXISTING_TARGETS}" 0 Done
		StrCpy "$ExistingTargetSectionFlags" ${SF_SELECTED}
		SectionSetFlags $CurrentSectionIndex ${SF_RO}
	Done:
FunctionEnd

Function ManualFlags
	; Sections are initially deselected and selectable.
	StrCmp "$SectionSelectionMode" "${SKIP_TARGET_CHECK}" 0 NoSkipTarget
		Return
	NoSkipTarget:
	StrCmp "$SectionSelectionMode" "${MISSING_TARGETS}" 0 NoMissingTargets
		StrCpy "$ExistingTargetSectionFlags" ${SF_RO}
		Return
	NoMissingTargets:
	StrCmp "$SectionSelectionMode" "${EXISTING_TARGETS}" 0 Done
		StrCpy "$ExistingTargetSectionFlags" 0
		SectionSetFlags $CurrentSectionIndex ${SF_RO}
	Done:
FunctionEnd

Function InitSection
	; Section text must match INI section name for automatic and manual selection.
	SectionSetText $CurrentSectionIndex "$IniSectionName"
	StrCmp "$SectionSelectionMode" "${SKIP_TARGET_CHECK}" 0 +2
		Return
	Push $0
	${ReadAndExpandIniEntry} "$IniSectionName" "trg" $0
	IfErrors Done
		IfFileExists "$0" 0 Done
			SectionSetFlags $CurrentSectionIndex $ExistingTargetSectionFlags
	Done:
	Pop $0
FunctionEnd

Function PreSelectSection ; $3 = INI section name
	StrCmp "$3" "$IniSectionName" Match
		StrCmp "$MultiSelectionMode" "${MULTIPLE_SELECTION}" +2
			StrCpy $0 "$3" ; stop LoopThroughValues
		Return
	Match:
	Call AutoFlags
	StrCpy $0 "$3" ; stop LoopThroughValues
FunctionEnd

Function CheckSelectable
	Push $0
	Push $1
	SectionGetFlags $CurrentSectionIndex $1
	IntOp $0 $1 & ${SF_RO}
	StrCmp $0 ${SF_RO} Done
		IntOp $0 $1 & ${SF_SELECTED}
		StrCmp $0 ${SF_SELECTED} 0 +2
			StrCpy $SelectedSectionIndex $CurrentSectionIndex
		Call AppendSelectable
	Done:
	Pop $1
	Pop $0
FunctionEnd

Function AppendSelectable
	StrCmp "$SelectableSectionIndices" "" Empty
		StrCpy $SelectableSectionIndices "$SelectableSectionIndices$DELIMITER$CurrentSectionIndex"
		Return
	Empty:
	StrCpy $SelectableSectionIndices "$CurrentSectionIndex"
FunctionEnd

Page components componentsPre componentsShow

Page instfiles
Function componentsPre
	StrCmp "$AutoRun" "" +2
		Abort
	Pop $0
FunctionEnd

Function componentsShow
	GetDlgItem $NextInstallButton $HWNDPARENT 1
	StrCmp $SelectedSectionIndex -1 0 +2
		EnableWindow $NextInstallButton 0
FunctionEnd

Function .onSelChange
	StrCmp "$MultiSelectionMode" "${MULTIPLE_SELECTION}" MultipleSelection
		Call SingleSelectionChanged
		Return
	MultipleSelection:
	Call MultipleSelectionChanged
FunctionEnd

Function SingleSelectionChanged
	StrCmp $0 $SelectedSectionIndex NoSelection
		StrCmp $SelectedSectionIndex -1 +2
			SectionSetFlags $SelectedSectionIndex 0
		StrCpy $SelectedSectionIndex $0
		EnableWindow $NextInstallButton 1
		Return
	NoSelection:
	StrCpy $SelectedSectionIndex -1
	EnableWindow $NextInstallButton 0
FunctionEnd

Function MultipleSelectionChanged
	StrCpy $SelectedSectionIndex -1
	${LoopThroughValues} "$SelectableSectionIndices" "$DELIMITER" "FindSelectedSection"
	StrCmp $SelectedSectionIndex -1 NoSelection
		EnableWindow $NextInstallButton 1
		Return
	NoSelection:
	EnableWindow $NextInstallButton 0
FunctionEnd

Function FindSelectedSection
	Push $0
	SectionGetFlags $3 $0
	StrCmp $0 ${SF_SELECTED} Found
		Pop $0
		Return
	Found:
	StrCpy $SelectedSectionIndex "$3"
	Pop $0
	StrCpy $0 "$3" ; stop LoopThroughValues
FunctionEnd
