#include "..\script_component.hpp"

// Text tool: places a new empty note with its left edge at the click and
// vertically centred on it, then focuses it for typing. It is only kept if
// text is entered (see fnc_createNoteCtrl's KillFocus).
// Params: [display, fx, fy]  (card fractions of the click)

params ["_display", "_fx", "_fy"];

private _notes = (RC_pages select RC_pageIndex) select 3;
if (count _notes >= RC_MAX_NOTES) exitWith {
    hint format [localize "STR_RC_MaxNotes", RC_MAX_NOTES];
    false
};

private _pen = ((missionNamespace getVariable ["RC_penIndex", 0]) max 0) min (count RC_PEN_COLORS - 1);
private _note = [
    RC_ROUND4((_fx max RC_PAPER_X0) min (RC_PAPER_X1 - RC_NOTE_MINW)),
    RC_ROUND4(((_fy - RC_NOTE_H / 2) max 0) min (1 - RC_NOTE_H)),
    "",
    _pen
];
_notes pushBack _note;

private _ctrl = [_display, _note] call RC_fnc_createNoteCtrl;
ctrlSetFocus _ctrl;
_ctrl ctrlSetBackgroundColor RC_EDIT_FOCUS_BG;      // in case SetFocus doesn't fire for a scripted focus

true
