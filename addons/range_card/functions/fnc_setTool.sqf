#include "..\script_component.hpp"

// Select the drawing tool and update the tool frames.
//   0 = Pen  (freehand)
//   1 = Line (press at the start, drag, release at the end)
//   2 = Erase (drag over ink to rub it out)
//   3 = Text  (click anywhere to place a text note)
// Remembered for the rest of the mission (not saved to the profile, so a
// new session always starts on the pen).
// Params: [toolIndex]

params [["_tool", 0, [0]]];

if (_tool < 0 || _tool > 3) then { _tool = 0 };

missionNamespace setVariable ["RC_tool", _tool];

private _display = findDisplay IDD_RC_DIALOG;
if (isNull _display) exitWith { true };

{
    (_display displayCtrl _x) ctrlSetBackgroundColor ([[0.3, 0.3, 0.3, 1], [1, 1, 1, 1]] select (_forEachIndex == _tool));
} forEach RC_TOOL_FRAMES;

[_display] call RC_fnc_updateEraserCursor;

true
