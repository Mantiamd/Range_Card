#include "..\script_component.hpp"

// Steps to the previous/next page and saves.
// Params: [delta]  -1 = previous, 1 = next

params [["_delta", 1, [0]]];

private _display = findDisplay IDD_RC_DIALOG;
if (isNull _display) exitWith { false };

private _new = ((RC_pageIndex + _delta) max 0) min (count RC_pages - 1);
if (_new == RC_pageIndex) exitWith { false };

// Commit the current page's latest edits before leaving it.
[_display] call RC_fnc_finishStroke;
[_display] call RC_fnc_storeCells;

RC_pageIndex = _new;
[_display] call RC_fnc_renderPage;
call RC_fnc_savePages;

true
