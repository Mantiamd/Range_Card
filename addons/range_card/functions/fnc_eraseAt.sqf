#include "..\script_component.hpp"

// Erases ink on the current page within RC_ERASER_RADIUS of one point.
// Touched strokes are replaced by the pieces left over (each redrawn);
// untouched strokes and their controls are kept as they are. Keeps the
// page's strokes and RC_strokeCtrls index-aligned.
// Params: [display, fx, fy]  (card fractions)
// Returns: true if anything was erased

params ["_display", "_ex", "_ey"];

private _strokes = (RC_pages select RC_pageIndex) select 2;
private _ctrlsAll = _display getVariable ["RC_strokeCtrls", []];

private _newStrokes = [];
private _newCtrls   = [];
private _changed    = false;

{
    _x params ["_pen", "_pts"];
    private _ctrls = _ctrlsAll param [_forEachIndex, []];
    ([_pts, _ex, _ey, RC_ERASER_RADIUS] call RC_fnc_erasePolyline) params ["_hit", "_pieces"];
    if (!_hit) then {
        _newStrokes pushBack _x;
        _newCtrls   pushBack _ctrls;
    } else {
        _changed = true;
        { ctrlDelete _x } forEach _ctrls;
        {
            private _piece = [_pen, _x];
            _newStrokes pushBack _piece;
            _newCtrls   pushBack ([_display, _piece] call RC_fnc_drawStroke);
        } forEach _pieces;
    };
} forEach _strokes;

if (_changed) then {
    // Mutate in place: RC_pages holds this same array.
    _strokes resize 0;
    _strokes append _newStrokes;
    _display setVariable ["RC_strokeCtrls", _newCtrls];
};

// Text notes: the eraser touching a note's box removes the whole note.
// (Iterate a copy: fnc_deleteNote edits RC_noteCtrls.)
(_display getVariable ["RC_cardRect", [0, 0, 0, 0]]) params ["_cx", "_cy", "_cw", "_ch"];
private _ux = _cx + _ex * _cw;
private _uy = _cy + _ey * _ch;
private _rx = RC_ERASER_RADIUS * _cw;
private _ry = RC_ERASER_RADIUS * _ch;
{
    (ctrlPosition _x) params ["_nx", "_ny", "_nw", "_nh"];
    if (_ux + _rx >= _nx && {_ux - _rx <= _nx + _nw} && {_uy + _ry >= _ny} && {_uy - _ry <= _ny + _nh}) then {
        [_display, _x] call RC_fnc_deleteNote;
        _changed = true;
    };
} forEach +(_display getVariable ["RC_noteCtrls", []]);

_changed
