#include "..\script_component.hpp"

// Pure geometry: removes the part of one stroke that lies inside a circle.
// The stroke is a flat point list [x1, y1, x2, y2, ...] in card fractions.
// Each segment is clipped exactly against the circle, so a long straight
// line erased in the middle becomes two shorter lines (not just thinned at
// its vertices).
//
// Params: [points, centreX, centreY, radius]
// Returns: [changed, pieces]
//   changed = false: the circle doesn't touch the stroke (pieces unused)
//   changed = true:  pieces = remaining point lists (may be empty = stroke gone)

params ["_pts", "_cx", "_cy", "_r"];

private _n  = floor ((count _pts) / 2);
private _r2 = _r * _r;

// Single point (a dot): erased if inside, untouched otherwise.
if (_n < 2) exitWith {
    private _dx = (_pts select 0) - _cx;
    private _dy = (_pts select 1) - _cy;
    [_dx * _dx + _dy * _dy <= _r2, []]
};

// Pass 1 (cheap, no allocation): does any segment come within the radius?
private _hit = false;
for "_i" from 0 to (_n - 2) do {
    private _px = _pts select (2 * _i);
    private _py = _pts select (2 * _i + 1);
    private _dx = (_pts select (2 * _i + 2)) - _px;
    private _dy = (_pts select (2 * _i + 3)) - _py;
    private _a  = _dx * _dx + _dy * _dy;
    private _t  = if (_a > 0) then { ((((_cx - _px) * _dx + (_cy - _py) * _dy) / _a) max 0) min 1 } else { 0 };
    private _ux = _px + _t * _dx - _cx;
    private _uy = _py + _t * _dy - _cy;
    if (_ux * _ux + _uy * _uy <= _r2) exitWith { _hit = true };
};
if (!_hit) exitWith { [false, []] };

// Pass 2: walk the segments, keeping the parts outside the circle.
// For segment p->q, points inside satisfy |p + t(q-p) - c| < r, i.e.
// a t^2 + b t + c2 < 0 with t in (t1, t2).
private _out = [];
private _cur = [];
for "_i" from 0 to (_n - 2) do {
    private _px = _pts select (2 * _i);
    private _py = _pts select (2 * _i + 1);
    private _qx = _pts select (2 * _i + 2);
    private _qy = _pts select (2 * _i + 3);
    private _dx = _qx - _px;
    private _dy = _qy - _py;
    private _fx = _px - _cx;
    private _fy = _py - _cy;
    private _a  = _dx * _dx + _dy * _dy;

    private _outside = true;
    private _t1 = 0;
    private _t2 = 1;
    if (_a > 0) then {
        private _b    = 2 * (_fx * _dx + _fy * _dy);
        private _c2   = _fx * _fx + _fy * _fy - _r2;
        private _disc = _b * _b - 4 * _a * _c2;
        if (_disc > 0) then {
            private _s = sqrt _disc;
            _t1 = (-_b - _s) / (2 * _a);
            _t2 = (-_b + _s) / (2 * _a);
            if (_t2 > 0 && {_t1 < 1}) then { _outside = false };
        };
    } else {
        // Zero-length segment (repeated point): inside or not.
        if (_fx * _fx + _fy * _fy <= _r2) then { _outside = false };
    };

    if (_outside) then {
        if (_cur isEqualTo []) then { _cur append [_px, _py] };
        _cur append [_qx, _qy];
    } else {
        // Keep p -> entry point, close the piece, restart at the exit point.
        if (_t1 > 0) then {
            if (_cur isEqualTo []) then { _cur append [_px, _py] };
            _cur append [RC_ROUND4(_px + _t1 * _dx), RC_ROUND4(_py + _t1 * _dy)];
        };
        if (count _cur >= 4) then { _out pushBack _cur };
        _cur = [];
        if (_t2 < 1) then {
            _cur = [RC_ROUND4(_px + _t2 * _dx), RC_ROUND4(_py + _t2 * _dy), _qx, _qy];
        };
    };
};
if (count _cur >= 4) then { _out pushBack _cur };

// Drop crumbs: two-point pieces shorter than half a pen step (they'd
// render as stray dots at the eraser's edge).
_out = _out select {
    count _x > 4 || {sqrt (((_x select 2) - (_x select 0)) ^ 2 + ((_x select 3) - (_x select 1)) ^ 2) >= RC_MIN_STEP / 2}
};

[true, _out]
