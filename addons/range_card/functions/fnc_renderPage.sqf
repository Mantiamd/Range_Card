#include "..\script_component.hpp"

// Shows the current page (RC_pages select RC_pageIndex): removes all ink on
// the canvas, redraws every stored stroke, fills the cell edit boxes and
// refreshes the page controls. Call fnc_finishStroke and fnc_storeCells
// BEFORE changing RC_pageIndex, so the old page keeps its latest edits.
// Params: [display]

params ["_display"];

if (isNull _display) exitWith { false };

// Remove existing ink (stored strokes + any half-drawn one).
{ { ctrlDelete _x } forEach _x } forEach (_display getVariable ["RC_strokeCtrls", []]);
{ ctrlDelete _x } forEach (_display getVariable ["RC_currentCtrls", []]);
_display setVariable ["RC_currentCtrls",  []];
_display setVariable ["RC_currentStroke", []];
_display setVariable ["RC_drawing",       false];
_display setVariable ["RC_eraseMode",     false];

private _page = RC_pages select RC_pageIndex;

// Undo history belongs to one page: reset it when a different page is
// shown (page switch, delete, handover). Re-rendering the same page (e.g.
// Undo restoring an erase) keeps it.
if ((_display getVariable ["RC_historyPageId", ""]) != (_page select 0)) then {
    _display setVariable ["RC_history", []];
    _display setVariable ["RC_historyPageId", _page select 0];
};

// Redraw strokes. RC_strokeCtrls stays index-aligned with the page's
// strokes array: entry i holds the controls of stroke i (Undo and the
// eraser rely on it).
private _all = [];
{
    _all pushBack ([_display, _x] call RC_fnc_drawStroke);
} forEach (_page select 2);
_display setVariable ["RC_strokeCtrls", _all];

// Text notes: recreate their edit boxes. Clear the note reference first so
// a KillFocus fired by the deletion can't touch the (new) page's data.
{
    _x setVariable ["RC_note", []];
    ctrlDelete _x;
} forEach (_display getVariable ["RC_noteCtrls", []]);
_display setVariable ["RC_noteCtrls", []];
{
    [_display, _x] call RC_fnc_createNoteCtrl;
} forEach (_page select 3);

// Cells. Iterate a COPY: ctrlSetText may fire EditChanged, whose handler
// (fnc_storeCells) writes all edit boxes back into the page while later
// boxes still hold the previous page's text.
private _cells = +(_page select 1);
{
    (_display displayCtrl _x) ctrlSetText (_cells select _forEachIndex);
} forEach RC_CELL_IDCS;

// Disarm any pending "Confirm?" (Clear / Delete Page) so a confirmation
// armed on one page can't act on the page now shown.
{
    private _key = format ["RC_confirm_%1", _x];
    if ((_display getVariable [_key, -10]) > 0) then {
        _display setVariable [_key, -10];
        (_display displayCtrl _x) ctrlSetText (_display getVariable [_key + "_text", ""]);
    };
} forEach [IDC_RC_CLEAR, IDC_RC_PAGE_DELETE];

[_display] call RC_fnc_updatePageControls;

true
