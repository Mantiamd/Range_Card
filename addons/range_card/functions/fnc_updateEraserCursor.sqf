#include "..\script_component.hpp"

// Moves the eraser outline (a square frame the size of the eraser) to the
// mouse while the Erase tool is selected and the cursor is over the paper;
// hides it otherwise. Called on every display MouseMoving and by setTool.
// Params: [display]

params ["_display"];

private _c = _display displayCtrl IDC_RC_ERASER_CURSOR;
if (isNull _c) exitWith { false };

if ((missionNamespace getVariable ["RC_tool", 0]) != 2) exitWith {
    if (ctrlShown _c) then { _c ctrlShow false };
    false
};

getMousePosition params ["_mx", "_my"];
(_display getVariable ["RC_cardRect", [0, 0, 0, 0]]) params ["_cx", "_cy", "_cw", "_ch"];
if (_cw <= 0) exitWith { false };
private _fx = (_mx - _cx) / _cw;
private _fy = (_my - _cy) / _ch;

if (_fx < RC_PAPER_X0 || {_fx > RC_PAPER_X1} || {_fy < 0} || {_fy > 1}) exitWith {
    if (ctrlShown _c) then { _c ctrlShow false };
    false
};

private _w = 2 * RC_ERASER_RADIUS * _cw;
private _h = 2 * RC_ERASER_RADIUS * _ch;
_c ctrlSetPosition [_mx - _w / 2, _my - _h / 2, _w, _h];
_c ctrlCommit 0;
if !(ctrlShown _c) then { _c ctrlShow true };

true
