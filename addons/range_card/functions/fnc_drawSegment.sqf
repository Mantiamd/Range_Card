#include "..\script_component.hpp"

// THE renderer. Draws one straight pen segment between two points given in
// card fractions and returns the controls it created. Everything that puts
// ink on the card (live drawing and re-rendering saved pages) goes through
// here, so swapping the rendering technique is a one-file change.
//
// Current technique: interpolated dot brush. Small solid RscText squares
// are spawned along the line, spaced at half their height so they overlap
// into a continuous stroke. (ctrlSetAngle is ignored on controls inside a
// controlsGroup, so rotated bars aren't an option.) The start point is not
// drawn, because the previous segment already ended there; a zero-length
// segment draws a single dot, which is how a stroke's first point / a click
// gets its mark.
//
// Optional reuse list: controls from a previous call are repositioned
// instead of recreated (extras are deleted, missing ones created). The line
// tool's live preview uses this so dragging doesn't churn hundreds of
// controls per mouse move.
//
// Params: [display, fx1, fy1, fx2, fy2, color, reuse (optional)]
// Returns: array of controls now drawing the segment

params ["_display", "_x1", "_y1", "_x2", "_y2", "_color", ["_reuse", [], [[]]]];

private _canvas = _display displayCtrl IDC_RC_CANVAS;
(_display getVariable ["RC_cardRect", [0, 0, 0, 0]]) params ["", "", "_cw", "_ch"];
private _aspect = _display getVariable ["RC_aspectDiv", 1];

// Canvas-relative UI coordinates (dots live inside the canvas group, which
// shares the card rect, so they inherit its clipping).
private _ax = _x1 * _cw;
private _ay = _y1 * _ch;
private _dx = (_x2 - _x1) * _cw;
private _dy = (_y2 - _y1) * _ch;

// Dots: width divided by aspect so they render visually square.
private _dotH = RC_PEN_THICKNESS;
private _dotW = RC_PEN_THICKNESS / _aspect;

// Visual length (horizontal UI units scaled to vertical-equivalent), so dot
// spacing is even in every direction.
private _len = sqrt ((_dx * _aspect) ^ 2 + _dy ^ 2);
private _steps = (ceil (_len / (_dotH * 0.5))) max 1;

private _ctrls = [];
for "_i" from 1 to _steps do {
    private _t = _i / _steps;
    private _dot = if (count _reuse >= _i) then {
        _reuse select (_i - 1)
    } else {
        _display ctrlCreate ["RC_RscText", -1, _canvas]
    };
    _dot ctrlSetPosition [
        _ax + _t * _dx - _dotW / 2,
        _ay + _t * _dy - _dotH / 2,
        _dotW,
        _dotH
    ];
    _dot ctrlSetBackgroundColor _color;
    _dot ctrlCommit 0;
    _ctrls pushBack _dot;
};

// Reused list was longer than needed: remove the leftovers.
for "_j" from _steps to (count _reuse - 1) do {
    ctrlDelete (_reuse select _j);
};

_ctrls
