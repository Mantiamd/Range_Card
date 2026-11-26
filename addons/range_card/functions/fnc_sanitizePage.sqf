#include "..\script_component.hpp"

// Validates a page from an untrusted source (the profile file today, other
// players' handovers later) and returns a clean copy, or [] if unusable.
// Wrong types are replaced, numbers clamped to 0..1, strings and counts
// capped, so nothing downstream has to re-check.
// Params: [page]

params ["_page"];

if !(_page isEqualType []) exitWith { [] };

// Types are checked by hand: typed param/params would still substitute the
// default but also log a script error for every bad value, and this input
// is untrusted by design (a hand-edited profile, another player's page).
private _id      = _page param [0, ""];
private _cells   = _page param [1, []];
private _strokes = _page param [2, []];
if !(_id isEqualType "")      then { _id = "" };
if !(_cells isEqualType [])   then { _cells = [] };
if !(_strokes isEqualType []) then { _strokes = [] };

if (_id == "") then { _id = (call RC_fnc_createPage) select 0 };
_id = _id select [0, 64];

private _cleanCells = [];
for "_i" from 0 to (count RC_CELL_IDCS - 1) do {
    private _c = _cells param [_i, ""];
    if !(_c isEqualType "") then { _c = "" };
    _cleanCells pushBack (_c select [0, RC_CELL_MAXCHARS(_i)]);
};

private _penMax = count RC_PEN_COLORS - 1;
private _cleanStrokes = [];
{
    if (count _cleanStrokes >= RC_MAX_STROKES) exitWith {};
    if (_x isEqualType []) then {
        private _pen = _x param [0, 0];
        private _pts = _x param [1, []];
        if (!(_pen isEqualType 0) || {!finite _pen}) then { _pen = 0 };
        if !(_pts isEqualType []) then { _pts = [] };
        _pen = ((round _pen) max 0) min _penMax;

        private _n = (count _pts) min RC_MAX_POINTS;
        _n = _n - (_n mod 2);                       // whole x/y pairs only
        private _clean = [];
        for "_j" from 0 to (_n - 1) do {
            private _v = _pts select _j;
            if (!(_v isEqualType 0) || {!finite _v}) then { _v = 0 };
            _clean pushBack ((_v max 0) min 1);
        };
        if (count _clean >= 2) then { _cleanStrokes pushBack [_pen, _clean] };
    };
} forEach _strokes;

// Notes (optional 4th element; older pages don't have it).
private _notes = _page param [3, []];
if !(_notes isEqualType []) then { _notes = [] };
private _cleanNotes = [];
{
    if (count _cleanNotes >= RC_MAX_NOTES) exitWith {};
    if (_x isEqualType []) then {
        private _nx = _x param [0, 0];
        private _ny = _x param [1, 0];
        private _nt = _x param [2, ""];
        private _np = _x param [3, 0];
        if (!(_nx isEqualType 0) || {!finite _nx}) then { _nx = 0 };
        if (!(_ny isEqualType 0) || {!finite _ny}) then { _ny = 0 };
        if (!(_np isEqualType 0) || {!finite _np}) then { _np = 0 };
        if ((_nt isEqualType "") && {_nt != ""}) then {
            _cleanNotes pushBack [
                (_nx max RC_PAPER_X0) min (RC_PAPER_X1 - RC_NOTE_MINW),
                (_ny max 0) min (1 - RC_NOTE_H),
                _nt select [0, RC_NOTE_MAXCHARS],
                ((round _np) max 0) min _penMax
            ];
        };
    };
} forEach _notes;

[_id, _cleanCells, _cleanStrokes, _cleanNotes]
