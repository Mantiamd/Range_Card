#include "..\script_component.hpp"

// Undoes the last action on the current page:
//   - an eraser drag: restores the strokes and notes as they were before it
//   - a stroke: removes it
// With no history (e.g. strokes from an earlier session) it removes the
// last stroke, so Undo still reaches saved strokes.

private _display = findDisplay IDD_RC_DIALOG;
if (isNull _display) exitWith { false };

[_display] call RC_fnc_finishStroke;

private _strokes = (RC_pages select RC_pageIndex) select 2;
private _history = _display getVariable ["RC_history", []];
private _entry   = if (_history isEqualTo []) then { ["stroke"] } else { _history deleteAt (count _history - 1) };

if ((_entry select 0) == "erase") exitWith {
    (_entry select 1) params ["_oldStrokes", "_oldNotes"];
    private _notes = (RC_pages select RC_pageIndex) select 3;
    _strokes resize 0;
    _strokes append _oldStrokes;
    _notes resize 0;
    _notes append _oldNotes;
    [_display] call RC_fnc_renderPage;              // same page id: history is kept
    true
};

if (_strokes isEqualTo []) exitWith { false };
_strokes deleteAt (count _strokes - 1);

private _ctrls = _display getVariable ["RC_strokeCtrls", []];
if !(_ctrls isEqualTo []) then {
    { ctrlDelete _x } forEach (_ctrls deleteAt (count _ctrls - 1));
};

true
