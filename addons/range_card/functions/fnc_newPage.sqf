#include "..\script_component.hpp"

// Adds a blank page at the end, switches to it and saves.

private _display = findDisplay IDD_RC_DIALOG;
if (isNull _display) exitWith { false };

if (count RC_pages >= RC_MAX_PAGES) exitWith {
    hint format [localize "STR_RC_MaxPages", RC_MAX_PAGES];
    false
};

[_display] call RC_fnc_finishStroke;
[_display] call RC_fnc_storeCells;

RC_pages pushBack (call RC_fnc_createPage);
RC_pageIndex = count RC_pages - 1;
[_display] call RC_fnc_renderPage;
call RC_fnc_savePages;

true
