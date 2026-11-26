#include "..\script_component.hpp"

// Loads the player's pages from profileNamespace into RC_pages /
// RC_pageIndex / RC_penIndex. Called once at postInit (and defensively by
// fnc_openRangeCard if that didn't happen). Every page is sanitised, so a
// corrupt or hand-edited profile can't break the dialog. Always leaves at
// least one page.

private _save   = profileNamespace getVariable [RC_SAVE_KEY, []];
private _pages  = [];
private _index  = 0;
private _pen    = 0;

if (_save isEqualType [] && {count _save >= 2} && {(_save select 0) isEqualTo RC_SAVE_VERSION}) then {
    // Silent type checks (typed params would log an error per bad value).
    private _savedPages = _save param [1, []];
    private _savedIndex = _save param [2, 0];
    private _savedPen   = _save param [3, 0];
    if !(_savedPages isEqualType []) then { _savedPages = [] };
    if (!(_savedIndex isEqualType 0) || {!finite _savedIndex}) then { _savedIndex = 0 };
    if (!(_savedPen isEqualType 0) || {!finite _savedPen}) then { _savedPen = 0 };
    {
        if (count _pages >= RC_MAX_PAGES) exitWith {};
        private _clean = [_x] call RC_fnc_sanitizePage;
        if !(_clean isEqualTo []) then { _pages pushBack _clean };
    } forEach _savedPages;
    _index = _savedIndex;
    _pen   = _savedPen;
};

if (_pages isEqualTo []) then { _pages pushBack (call RC_fnc_createPage) };

RC_pages     = _pages;
RC_pageIndex = ((round _index) max 0) min (count _pages - 1);
RC_penIndex  = ((round _pen) max 0) min (count RC_PEN_COLORS - 1);

true
