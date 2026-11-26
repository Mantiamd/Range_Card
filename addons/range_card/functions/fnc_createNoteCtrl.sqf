#include "..\script_component.hpp"

// Creates the edit box for one note of the shown page and wires it up.
// The note array itself (an element of the page's notes) is stored on the
// control, so typing writes straight into the page data. Losing focus with
// no text removes the note.
// Params: [display, note]  note = [x, y, text, penIndex] (by reference)
// Returns: the control

params ["_display", "_note"];
_note params ["_nx", "_ny", "_text", "_pen"];

(_display getVariable ["RC_cardRect", [0, 0, 0, 0]]) params ["_cx", "_cy", "_cw", "_ch"];
private _h = RC_NOTE_H * _ch;

private _ctrl = _display ctrlCreate ["RC_Note", -1];
_ctrl ctrlSetPosition [_cx + _nx * _cw, _cy + _ny * _ch, RC_NOTE_MINW * _cw, _h];
_ctrl ctrlSetFontHeight (_h * 0.85);
_ctrl ctrlSetTextColor ((RC_PEN_COLORS) select _pen);
_ctrl ctrlSetText _text;
_ctrl ctrlCommit 0;
_ctrl setVariable ["RC_note", _note];
[_ctrl] call RC_fnc_fitNote;

_ctrl ctrlAddEventHandler ["EditChanged", {
    params ["_ctrl", "_newText"];
    (_ctrl getVariable ["RC_note", []]) set [2, _newText select [0, RC_NOTE_MAXCHARS]];
    [_ctrl] call RC_fnc_fitNote;
    false
}];
_ctrl ctrlAddEventHandler ["SetFocus", {
    params ["_ctrl"];
    _ctrl ctrlSetBackgroundColor RC_EDIT_FOCUS_BG;
    false
}];
_ctrl ctrlAddEventHandler ["KillFocus", {
    params ["_ctrl"];
    _ctrl ctrlSetBackgroundColor RC_EDIT_IDLE_BG;
    private _note = _ctrl getVariable ["RC_note", []];
    if (_note isEqualTo []) exitWith {};
    _note set [2, (ctrlText _ctrl) select [0, RC_NOTE_MAXCHARS]];
    if ((_note select 2) == "") then { [ctrlParent _ctrl, _ctrl] call RC_fnc_deleteNote };
    false
}];
// A click on a note must not be treated as the end of an eaten stroke drag.
_ctrl ctrlAddEventHandler ["MouseButtonUp", {
    params ["_ctrl", "_button"];
    if (_button == 0) then { [ctrlParent _ctrl] call RC_fnc_finishStroke };
    false
}];

(_display getVariable ["RC_noteCtrls", []]) pushBack _ctrl;
_ctrl
