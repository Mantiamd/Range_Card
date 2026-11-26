#include "..\script_component.hpp"

// Records an undoable action for the shown page: ["stroke"] or
// ["erase", strokesBefore]. Oldest entries drop off past RC_HISTORY_MAX.
// Params: [display, entry]

params ["_display", "_entry"];

private _h = _display getVariable ["RC_history", []];
_h pushBack _entry;
if (count _h > RC_HISTORY_MAX) then { _h deleteAt 0 };
_display setVariable ["RC_history", _h];

true
