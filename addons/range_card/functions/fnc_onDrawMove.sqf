#include "..\script_component.hpp"

// Display-level MouseMoving. Runs constantly while the dialog is open, so
// it early-outs unless a stroke started by fnc_onDrawStart is active.
// Each accepted sample is appended to the stroke's point list (card
// fractions) and drawn as one segment from the previous point.
// Params: [display, xPos, yPos]

params ["_display"];

if !(_display getVariable ["RC_drawing", false]) exitWith { false };

// Release check: ask the engine for the real LMB state. If the button is up,
// the MouseButtonUp was eaten by a control, so finish the stroke here.
// (MouseHolding is NOT a button heartbeat: it fires while the mouse is
// stationary, which is why the old 0.5s heartbeat cut long drags short.)
// UNVERIFIED: inputMouse values while a dialog is open. So a zero reading is
// only trusted once inputMouse has reported the button held during THIS
// stroke (RC_lmbSeen, reset in fnc_onDrawStart). If inputMouse never reads
// non-zero inside dialogs, this check stays dormant and strokes are ended
// by the display/control MouseButtonUp handlers instead of being cut to a
// single dot. Set RC_debug = true to see the value live.
private _lmb = inputMouse 0;
if (_lmb != 0) then { _display setVariable ["RC_lmbSeen", true] };
if (_lmb == 0 && {_display getVariable ["RC_lmbSeen", false]}) exitWith {
    [_display] call RC_fnc_finishStroke;
    false
};

getMousePosition params ["_xAbs", "_yAbs"];
(_display getVariable ["RC_cardRect", [0, 0, 0, 0]]) params ["_cx", "_cy", "_cw", "_ch"];
if (_cw <= 0 || _ch <= 0) exitWith { false };

// Card fractions, clamped to the paper so a stroke dragged off the edge
// rides along it instead of inking the transparent margins.
private _fx = RC_ROUND4((((_xAbs - _cx) / _cw) max RC_PAPER_X0) min RC_PAPER_X1);
private _fy = RC_ROUND4((((_yAbs - _cy) / _ch) max 0) min 1);

(_display getVariable ["RC_lastPoint", [_fx, _fy]]) params ["_lx", "_ly"];

// Eraser: sweep the eraser along the path from the last point in steps of
// half its radius, so fast drags don't skip ink.
if (_display getVariable ["RC_eraseMode", false]) exitWith {
    private _dist = sqrt ((_fx - _lx) ^ 2 + (_fy - _ly) ^ 2);
    if (_dist < RC_ERASER_RADIUS * 0.5) exitWith { false };
    private _steps = ceil (_dist / (RC_ERASER_RADIUS * 0.5));
    for "_i" from 1 to _steps do {
        private _t = _i / _steps;
        if ([_display, _lx + _t * (_fx - _lx), _ly + _t * (_fy - _ly)] call RC_fnc_eraseAt) then {
            _display setVariable ["RC_eraseChanged", true];
        };
    };
    _display setVariable ["RC_lastPoint", [_fx, _fy]];
    false
};

private _stroke = _display getVariable ["RC_currentStroke", []];
if (_stroke isEqualTo []) exitWith { false };
_stroke params ["_pen", "_pts"];
private _color = _display getVariable ["RC_strokeColor", [RC_PEN_BLACK]];

// Line tool: the stroke is always exactly [start, end]. Redraw the preview
// by repositioning its existing dots (reuse list), so the line follows the
// cursor until release commits it (fnc_finishStroke).
// Holding Shift snaps the angle to RC_LINE_SNAP_DEG steps (0 = right,
// 90 = down). The card rect is visually square, so angles in card-fraction
// space are true visual angles. Also called by the Shift key handlers in
// fnc_openRangeCard, so pressing/releasing Shift re-snaps without moving.
if (_display getVariable ["RC_lineMode", false]) exitWith {
    private _x0 = _pts select 0;
    private _y0 = _pts select 1;
    private _ex = _fx;
    private _ey = _fy;

    if (_display getVariable ["RC_shift", false]) then {
        private _len = sqrt ((_fx - _x0) ^ 2 + (_fy - _y0) ^ 2);
        if (_len > 0) then {
            private _ang = RC_LINE_SNAP_DEG * round (((_fy - _y0) atan2 (_fx - _x0)) / RC_LINE_SNAP_DEG);
            private _c = cos _ang;
            private _s = sin _ang;
            // Shorten (never bend) the snapped line so it stays on the paper.
            if (_c >  0.0001) then { _len = _len min ((RC_PAPER_X1 - _x0) / _c) };
            if (_c < -0.0001) then { _len = _len min ((RC_PAPER_X0 - _x0) / _c) };
            if (_s >  0.0001) then { _len = _len min ((1 - _y0) / _s) };
            if (_s < -0.0001) then { _len = _len min ((0 - _y0) / _s) };
            _ex = RC_ROUND4(_x0 + _len * _c);
            _ey = RC_ROUND4(_y0 + _len * _s);
        };
    };

    // Nothing visibly changed since the last preview: skip the redraw.
    if (count _pts == 4 && {sqrt ((_ex - _lx) ^ 2 + (_ey - _ly) ^ 2) < RC_MIN_STEP / 2}) exitWith { false };

    _pts resize 2;
    _pts pushBack _ex;
    _pts pushBack _ey;
    _display setVariable ["RC_currentCtrls", [
        _display, _x0, _y0, _ex, _ey, _color,
        _display getVariable ["RC_currentCtrls", []]
    ] call RC_fnc_drawSegment];
    _display setVariable ["RC_lastPoint", [_ex, _ey]];
    false
};

// Drop micro-moves: keeps point lists (and the save file) small. The card
// rect is visually square, so fraction distance is visually even.
// No jump rejection: with the real button state checked above, a big gap
// is a genuine fast stroke and gets interpolated like any other.
if (sqrt ((_fx - _lx) ^ 2 + (_fy - _ly) ^ 2) < RC_MIN_STEP) exitWith { false };

_pts pushBack _fx;
_pts pushBack _fy;
(_display getVariable ["RC_currentCtrls", []]) append
    ([_display, _lx, _ly, _fx, _fy, _color] call RC_fnc_drawSegment);
_display setVariable ["RC_lastPoint", [_fx, _fy]];

// Very long stroke: close it and carry on seamlessly in a new one from the
// same point, so no single stroke exceeds RC_MAX_POINTS (save/handover cap).
if (count _pts >= RC_MAX_POINTS) then {
    [_display] call RC_fnc_finishStroke;
    if (count ((RC_pages select RC_pageIndex) select 2) < RC_MAX_STROKES) then {
        _display setVariable ["RC_currentStroke", [_pen, [_fx, _fy]]];
        _display setVariable ["RC_currentCtrls",  []];
        _display setVariable ["RC_drawing",       true];
    };
};

false
