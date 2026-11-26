#include "..\script_component.hpp"

// Wipes all ink and text notes on the current page (form cells are kept). Because drawings are
// now saved, this needs a second click within 3s to confirm.

private _display = findDisplay IDD_RC_DIALOG;
if (isNull _display) exitWith { false };

if !([_display, IDC_RC_CLEAR] call RC_fnc_confirmClick) exitWith { false };

[_display] call RC_fnc_finishStroke;

{ { ctrlDelete _x } forEach _x } forEach (_display getVariable ["RC_strokeCtrls", []]);
_display setVariable ["RC_strokeCtrls", []];
((RC_pages select RC_pageIndex) select 2) resize 0;
{
    _x setVariable ["RC_note", []];
    ctrlDelete _x;
} forEach (_display getVariable ["RC_noteCtrls", []]);
_display setVariable ["RC_noteCtrls", []];
((RC_pages select RC_pageIndex) select 3) resize 0;
_display setVariable ["RC_history", []];            // Clear is confirmed and final

true
