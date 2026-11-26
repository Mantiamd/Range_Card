#include "..\script_component.hpp"

// Copies the text of every cell edit box into the current page's cells.
// Called whenever a cell changes or loses focus, and before page switches /
// close, so typed text is never lost. Null controls (dialog tearing down)
// are skipped rather than read as "" so they can't wipe saved text.
// Params: [display]

params ["_display"];

if (isNull _display || {isNil "RC_pages"}) exitWith { false };

private _cells = (RC_pages select RC_pageIndex) select 1;
{
    private _ctrl = _display displayCtrl _x;
    if (!isNull _ctrl) then {
        _cells set [_forEachIndex, (ctrlText _ctrl) select [0, RC_CELL_MAXCHARS(_forEachIndex)]];
    };
} forEach RC_CELL_IDCS;

true
