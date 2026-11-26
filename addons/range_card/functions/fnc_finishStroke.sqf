#include "..\script_component.hpp"

// Single place that ends the in-progress stroke. Called from:
//   - fnc_onDrawEnd    (display MouseButtonUp, the normal path)
//   - fnc_onDrawMove   (button found to be up mid-move: release was eaten)
//   - fnc_onDrawStart  (a new click while a stroke is still marked active)
//   - control-level MouseButtonUp on cells/buttons (they can eat the
//     display-level release)
//   - page switch / close
// Commits the stroke's points to the current page and its controls to
// RC_strokeCtrls (kept index-aligned for Undo). Safe to call when nothing
// is being drawn.
// Params: [display]

params ["_display"];

if (isNull _display) exitWith { false };
if !(_display getVariable ["RC_drawing", false]) exitWith { false };

_display setVariable ["RC_drawing", false];

// Eraser drag: nothing to commit (ink was removed live). Record it for Undo
// only if it actually erased something.
if (_display getVariable ["RC_eraseMode", false]) exitWith {
    _display setVariable ["RC_eraseMode", false];
    if (_display getVariable ["RC_eraseChanged", false]) then {
        [_display, ["erase", _display getVariable ["RC_eraseSnapshot", []]]] call RC_fnc_pushHistory;
    };
    _display setVariable ["RC_eraseSnapshot", []];
    _display setVariable ["RC_eraseChanged", false];
    true
};

private _stroke = _display getVariable ["RC_currentStroke", []];
private _ctrls  = _display getVariable ["RC_currentCtrls", []];

// A line needs two distinct points: a click without a drag (or a tiny
// jitter shorter than RC_MIN_STEP) in Line mode leaves nothing. A freehand
// click still leaves a dot.
private _valid = count _stroke == 2 && {count (_stroke select 1) >= 2};
if (_valid && {_display getVariable ["RC_lineMode", false]}) then {
    (_stroke select 1) params [["_x0", 0], ["_y0", 0], ["_x1", 0], ["_y1", 0]];
    _valid = count (_stroke select 1) >= 4 && {sqrt ((_x1 - _x0) ^ 2 + (_y1 - _y0) ^ 2) >= RC_MIN_STEP};
};
_display setVariable ["RC_lineMode", false];

if (_valid) then {
    ((RC_pages select RC_pageIndex) select 2) pushBack _stroke;
    (_display getVariable ["RC_strokeCtrls", []]) pushBack _ctrls;
    [_display, ["stroke"]] call RC_fnc_pushHistory;
} else {
    { ctrlDelete _x } forEach _ctrls;
};

_display setVariable ["RC_currentStroke", []];
_display setVariable ["RC_currentCtrls",  []];

true
