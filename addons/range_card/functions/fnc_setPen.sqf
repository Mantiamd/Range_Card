#include "..\script_component.hpp"

// Select the pen colour used for new strokes and update the swatch frames.
// Existing strokes keep the colour they were drawn with.
// The choice is remembered for the rest of the mission (missionNamespace),
// so reopening the card keeps the last pen.
// Params: [penIndex]  0 = black, 1 = grey, 2 = red

params [["_index", 0, [0]]];

private _colors = RC_PEN_COLORS;
if (_index < 0 || _index >= count _colors) then { _index = 0 };

missionNamespace setVariable ["RC_penIndex", _index];

private _display = findDisplay IDD_RC_DIALOG;
if (isNull _display) exitWith { true };

// Selected frame white, the others dark grey.
{
    private _frame = _display displayCtrl _x;
    _frame ctrlSetBackgroundColor ([[0.3, 0.3, 0.3, 1], [1, 1, 1, 1]] select (_forEachIndex == _index));
} forEach RC_PEN_FRAMES;

true
