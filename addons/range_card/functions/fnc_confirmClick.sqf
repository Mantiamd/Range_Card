#include "..\script_component.hpp"

// Two-click confirmation for destructive buttons (Clear, Delete Page).
// First click: button text becomes "Confirm?" for 3 seconds, returns false.
// Second click within that window: restores the text, returns true.
// No modal dialogs are used (they block mouse input to the card).
// Params: [display, idc]
// Returns: true if the action should go ahead

params ["_display", "_idc"];

private _ctrl    = _display displayCtrl _idc;
private _key     = format ["RC_confirm_%1", _idc];
private _textKey = _key + "_text";
private _armedAt = _display getVariable [_key, -10];

if (diag_tickTime - _armedAt < 3) exitWith {
    _display setVariable [_key, -10];
    _ctrl ctrlSetText (_display getVariable [_textKey, ctrlText _ctrl]);
    true
};

private _now = diag_tickTime;
// Capture the button's real label once; re-arming must never record
// "Confirm?" itself as the label to restore.
if (isNil { _display getVariable _textKey }) then {
    _display setVariable [_textKey, ctrlText _ctrl];
};
_display setVariable [_key, _now];
_ctrl ctrlSetText localize "STR_RC_Confirm";

// Disarm after 3s unless it was confirmed (or re-armed) in the meantime.
[{
    params ["_display", "_idc", "_key", "_textKey", "_armedAt"];
    if (isNull _display) exitWith {};
    if ((_display getVariable [_key, -10]) == _armedAt) then {
        _display setVariable [_key, -10];
        (_display displayCtrl _idc) ctrlSetText (_display getVariable [_textKey, ""]);
    };
}, [_display, _idc, _key, _textKey, _now], 3] call CBA_fnc_waitAndExecute;

false
