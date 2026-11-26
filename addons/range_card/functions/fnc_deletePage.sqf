#include "..\script_component.hpp"

// Deletes the current page (needs a second click within 3s to confirm) and
// saves. Deleting the only page leaves a fresh blank one.

private _display = findDisplay IDD_RC_DIALOG;
if (isNull _display) exitWith { false };

if !([_display, IDC_RC_PAGE_DELETE] call RC_fnc_confirmClick) exitWith { false };

[_display] call RC_fnc_finishStroke;

RC_pages deleteAt RC_pageIndex;
if (RC_pages isEqualTo []) then { RC_pages pushBack (call RC_fnc_createPage) };
RC_pageIndex = RC_pageIndex min (count RC_pages - 1);

[_display] call RC_fnc_renderPage;
call RC_fnc_savePages;

true
