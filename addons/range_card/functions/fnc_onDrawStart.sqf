#include "..\script_component.hpp"

// Display-level MouseButtonDown. Fires regardless of which control is under
// the cursor, so we filter out clicks that land off the paper or on top of
// an editable cell (letting the cell take focus like a normal edit box).
// Starts a new stroke in the current pen colour.
// Params: [display, button, xPos, yPos, shift, ctrl, alt]

params ["_display", "_button", "", "", ["_shift", false]];

// Real Shift state at click time (covers Shift pressed before the dialog
// had focus); the KeyDown/KeyUp handlers keep it current during a drag.
_display setVariable ["RC_shift", _shift];

if (_button != 0) exitWith { false };            // LMB only

// Always resample with getMousePosition: the event's x/y are not reliably
// in the same coordinate system as ctrlPosition (safeZone/UI-size mismatch).
// ACE does the same (ace_common CompassControl, ace_inventory).
getMousePosition params ["_xAbs", "_yAbs"];

// Paper gate: the card rect is the whole texture, which has transparent
// margins left and right; only the RC_PAPER_X0..X1 band is paper.
(_display getVariable ["RC_cardRect", [0, 0, 0, 0]]) params ["_cx", "_cy", "_cw", "_ch"];
if (_cw <= 0 || _ch <= 0) exitWith { false };
private _fx = (_xAbs - _cx) / _cw;
private _fy = (_yAbs - _cy) / _ch;
if (_fx < RC_PAPER_X0 || _fx > RC_PAPER_X1 || _fy < 0 || _fy > 1) exitWith { false };

// Cell gate: a click on an edit box focuses it instead of drawing.
private _overCell = (_display getVariable ["RC_cellRects", []]) findIf {
    _x params ["_ex", "_ey", "_ew", "_eh"];
    _xAbs >= _ex && _xAbs <= _ex + _ew && _yAbs >= _ey && _yAbs <= _ey + _eh
};
if (_overCell != -1) exitWith { false };

// Same for text notes: a click on a note edits it.
private _overNote = (_display getVariable ["RC_noteCtrls", []]) findIf {
    (ctrlPosition _x) params ["_ex", "_ey", "_ew", "_eh"];
    _xAbs >= _ex && _xAbs <= _ex + _ew && _yAbs >= _ey && _yAbs <= _ey + _eh
};
if (_overNote != -1) exitWith { false };

// If a previous release was eaten and a stroke is still marked active,
// finish it before starting a new one.
[_display] call RC_fnc_finishStroke;

_fx = RC_ROUND4(_fx);
_fy = RC_ROUND4(_fy);

// Text tool: place a note here and start typing. No stroke.
if ((missionNamespace getVariable ["RC_tool", 0]) == 3) exitWith {
    [_display, _fx, _fy] call RC_fnc_addNote;
    false
};

// Eraser: snapshot the page's ink and notes (for Undo), erase under the
// cursor now, and keep erasing along the drag in fnc_onDrawMove. Allowed on
// a full page.
if ((missionNamespace getVariable ["RC_tool", 0]) == 2) exitWith {
    private _page = RC_pages select RC_pageIndex;
    _display setVariable ["RC_eraseSnapshot", [+(_page select 2), +(_page select 3)]];
    _display setVariable ["RC_eraseChanged",  [_display, _fx, _fy] call RC_fnc_eraseAt];
    _display setVariable ["RC_lastPoint",     [_fx, _fy]];
    _display setVariable ["RC_lmbSeen",       false];
    _display setVariable ["RC_lineMode",      false];
    _display setVariable ["RC_eraseMode",     true];
    _display setVariable ["RC_drawing",       true];
    false
};

if (count ((RC_pages select RC_pageIndex) select 2) >= RC_MAX_STROKES) exitWith {
    hint localize "STR_RC_PageFull";
    false
};

private _colors = RC_PEN_COLORS;
private _pen = ((missionNamespace getVariable ["RC_penIndex", 0]) max 0) min (count _colors - 1);
private _color = _colors select _pen;

// Stroke = [penIndex, [x1, y1, ...]] in card fractions (see
// script_component.hpp). The first point gets a dot straight away so a
// plain click leaves a mark.
_display setVariable ["RC_strokeColor",   _color];
_display setVariable ["RC_currentStroke", [_pen, [_fx, _fy]]];
_display setVariable ["RC_currentCtrls",  [_display, _fx, _fy, _fx, _fy, _color] call RC_fnc_drawSegment];
_display setVariable ["RC_lastPoint",     [_fx, _fy]];
_display setVariable ["RC_lmbSeen",       false];   // see fnc_onDrawMove
// Line tool: this stroke is a straight line from here to the release point.
_display setVariable ["RC_lineMode", (missionNamespace getVariable ["RC_tool", 0]) == 1];
_display setVariable ["RC_drawing",       true];

false
