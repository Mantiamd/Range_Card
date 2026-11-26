#include "..\script_component.hpp"

// Sizes a note's edit box to its text: measured text width plus a little
// room for the caret, at least RC_NOTE_MINW, never past the paper's right
// edge. Called when a note is created and on every keystroke.
// Params: [noteCtrl]

params ["_ctrl"];

private _display = ctrlParent _ctrl;
(_display getVariable ["RC_cardRect", [0, 0, 0, 0]]) params ["_cx", "", "_cw"];
(ctrlPosition _ctrl) params ["_x", "_y", "", "_h"];

// ctrlTextWidth measures the text with the control's own font and size.
// (getTextWidth isn't available in this Arma version.) If it reports 0 for
// non-empty text, fall back to an estimate from the character count.
private _text  = ctrlText _ctrl;
private _textW = ctrlTextWidth _ctrl;
if (_textW <= 0 && {_text != ""}) then { _textW = (count _text) * _h * 0.85 * 0.55 };
private _w = ((_textW + _h * 0.6) max (RC_NOTE_MINW * _cw)) min ((_cx + RC_PAPER_X1 * _cw) - _x);

_ctrl ctrlSetPosition [_x, _y, _w, _h];
_ctrl ctrlCommit 0;

true
