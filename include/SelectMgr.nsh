; Uses global variables initialized by InitMgr.nsh: $AUT, $DLM, $INI.

Var SectionSelectionMode
Var MultiSelectionMode
Var CurrentSectionIndex
Var IniSectionName
Var ExistingTargetSectionFlags
Var SelectableSectionIndices
Var NextInstallButton

; 1000 hidden sections become runtime components, each passing its index to Install.
!include ".\include\InstSections.nsh"

!include ".\include\ConfigMgr.nsh"
!include ".\include\LoopThroughValues.nsh"
!include ".\external\GetSectionNames.nsh"
!include "Sections.nsh"

!define SELECTMGR_MISSING_TARGETS "missing"
!define SELECTMGR_EXISTING_TARGETS "existing"
!define SELECTMGR_SKIP_TARGET_CHECK "skip"
!define SELECTMGR_MULTIPLE_SELECTION true
!define SELECTMGR_SINGLE_SELECTION false

!define InitSelect '!insertmacro InitSelect'

!macro InitSelect _SectionSelectionMode _MultiSelectionMode
	StrCpy $SectionSelectionMode ${_SectionSelectionMode}
	StrCpy $MultiSelectionMode ${_MultiSelectionMode}
	StrCpy $CurrentSectionIndex 0
	Call InitSelect
!macroend

Function InitSelect
	StrCmp "$AUT" "" ManualSelection
		SetAutoClose true
		${LoopThroughValues} "$AUT" "$DLM" "AutoSelect"
		Return
	ManualSelection:
	${GetSectionNames} $INI "ManualSelect"
FunctionEnd

Function AutoSelect						; $3 = INI section name
	StrCpy $IniSectionName "$3"
	Call AutoFlags
	Call InitSection
	StrCmp "$MultiSelectionMode" "${SELECTMGR_MULTIPLE_SELECTION}" MultipleSelection
		StrCpy $0 $3					; override $0 used by LoopThroughValues to stop loop
		Return
	MultipleSelection:
	IntOp $CurrentSectionIndex $CurrentSectionIndex + 1
FunctionEnd

Function ManualSelect					; $9 = INI section name
	StrCpy $IniSectionName "$9"
	StrCmp "$IniSectionName" "${INSTNAME}" Done
		Call ManualFlags
		Call InitSection
		Call CheckSelectable
	Done:
	IntOp $CurrentSectionIndex $CurrentSectionIndex + 1
	Push $0
FunctionEnd

Function InitSection
	; Section text must match INI section name for automatic and manual selection.
	SectionSetText $CurrentSectionIndex "$IniSectionName"
	StrCmp "$SectionSelectionMode" "${SELECTMGR_SKIP_TARGET_CHECK}" 0 +2
		Return
	${IfTarget} "$IniSectionName" "CheckExisting"
FunctionEnd

Function CheckExisting
	SectionSetFlags $CurrentSectionIndex $ExistingTargetSectionFlags
FunctionEnd

Function AutoFlags
	StrCmp "$SectionSelectionMode" "${SELECTMGR_SKIP_TARGET_CHECK}" 0 NoSkipTarget
		SectionSetFlags $CurrentSectionIndex ${SF_SELECTED}
		Return
	NoSkipTarget:
	StrCmp "$SectionSelectionMode" "${SELECTMGR_MISSING_TARGETS}" 0 NoMissingTargets
		StrCpy "$ExistingTargetSectionFlags" ${SF_RO}
		SectionSetFlags $CurrentSectionIndex ${SF_SELECTED}
		Return
	NoMissingTargets:
	StrCmp "$SectionSelectionMode" "${SELECTMGR_EXISTING_TARGETS}" 0 Done
		StrCpy "$ExistingTargetSectionFlags" ${SF_SELECTED}
		SectionSetFlags $CurrentSectionIndex ${SF_RO}
	Done:
FunctionEnd

Function ManualFlags
	; Sections are initially deselected and selectable.
	StrCmp "$SectionSelectionMode" "${SELECTMGR_SKIP_TARGET_CHECK}" 0 NoSkipTarget
		Return
	NoSkipTarget:
	StrCmp "$SectionSelectionMode" "${SELECTMGR_MISSING_TARGETS}" 0 NoMissingTargets
		StrCpy "$ExistingTargetSectionFlags" ${SF_RO}
		Return
	NoMissingTargets:
	StrCmp "$SectionSelectionMode" "${SELECTMGR_EXISTING_TARGETS}" 0 Done
		StrCpy "$ExistingTargetSectionFlags" 0
		SectionSetFlags $CurrentSectionIndex ${SF_RO}
	Done:
FunctionEnd

Function CheckSelectable
	Push $0
	SectionGetFlags $CurrentSectionIndex $0
	IntOp $0 $0 & ${SF_RO}
	StrCmp $0 ${SF_RO} +2
		Call AppendSelectable
	Pop $0
FunctionEnd

Function AppendSelectable
	StrCmp "$SelectableSectionIndices" "" Empty
		StrCpy $SelectableSectionIndices "$SelectableSectionIndices$DLM$CurrentSectionIndex"
		Return
	Empty:
	StrCpy $SelectableSectionIndices "$CurrentSectionIndex"
FunctionEnd

Page components componentsPre componentsShow

Page instfiles
Function componentsPre
	StrCmp "$AUT" "" +2
		Abort
	Pop $0
FunctionEnd

Function componentsShow
	GetDlgItem $NextInstallButton $HWNDPARENT 1
	EnableWindow $NextInstallButton 0
FunctionEnd

Function .onSelChange
	StrCmp "$MultiSelectionMode" "${SELECTMGR_MULTIPLE_SELECTION}" MultipleSelection
		Call SingleSelectionChanged
		Return
	MultipleSelection:
	Call MultipleSelectionChanged
FunctionEnd

Function SingleSelectionChanged
	StrCmp $0 $CurrentSectionIndex NoSelection
		StrCmp $CurrentSectionIndex -1 +2
			SectionSetFlags $CurrentSectionIndex 0
		StrCpy $CurrentSectionIndex $0
		EnableWindow $NextInstallButton 1
		Return
	NoSelection:
	StrCpy $CurrentSectionIndex -1
	EnableWindow $NextInstallButton 0
FunctionEnd

Function MultipleSelectionChanged
	StrCpy $CurrentSectionIndex -1
	${LoopThroughValues} "$SelectableSectionIndices" "$DLM" "FindSelectedSection"
	StrCmp $CurrentSectionIndex -1 NoSelection
		EnableWindow $NextInstallButton 1
		Return
	NoSelection:
	EnableWindow $NextInstallButton 0
FunctionEnd

Function FindSelectedSection
	Push $0								; section_flags
	SectionGetFlags $3 $0
	StrCmp $0 ${SF_SELECTED} Found
		Pop $0							; restore $0 used by LoopThroughValues
		Return
	Found:
	StrCpy $CurrentSectionIndex "$3"
	Pop $0								; restore $0 used by LoopThroughValues
	StrCpy $0 "$3"						; override it to stop loop
FunctionEnd
