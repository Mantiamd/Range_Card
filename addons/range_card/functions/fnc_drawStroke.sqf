#include "..\script_component.hpp"

// Draws one whole stored stroke ([penIndex, points]) and returns its
// controls. Used by fnc_renderPage and the eraser (which redraws the pieces
// left after a stroke is split). A one-point stroke draws a single dot.
// Params: [display, stroke]

params ["_display", "_stroke"];
_stroke params ["_pen", "_pts"];

private _color = (RC_PEN_COLORS) select _pen;
private _ctrls = [];
private _lx = _pts select 0;
private _ly = _pts select 1;
for "_i" from 0 to ((count _pts) - 2) step 2 do {
    private _px = _pts select _i;
    private _py = _pts select (_i + 1);
    _ctrls append ([_display, _lx, _ly, _px, _py, _color] call RC_fnc_drawSegment);
    _lx = _px;
    _ly = _py;
};

_ctrls
