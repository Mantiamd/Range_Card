#include "..\script_component.hpp"

// Display-level MouseButtonUp. Finalises the in-progress stroke (pushes it
// onto the undo stack). See fnc_finishStroke for the other callers.
// Params: [display, button, xPos, yPos, shift, ctrl, alt]

params ["_display", "_button"];

if (_button != 0) exitWith { false };

[_display] call RC_fnc_finishStroke;

false
