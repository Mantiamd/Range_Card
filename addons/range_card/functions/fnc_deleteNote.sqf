#include "..\script_component.hpp"

// Removes one note: its data from the shown page and its edit box.
// Params: [display, noteCtrl]

params ["_display", "_ctrl"];

if (isNull _display || {isNull _ctrl}) exitWith { false };

private _note  = _ctrl getVariable ["RC_note", []];
private _notes = (RC_pages select RC_pageIndex) param [3, []];
private _i = _notes findIf { _x isEqualTo _note };
if (_i != -1) then { _notes deleteAt _i };

private _list = _display getVariable ["RC_noteCtrls", []];
private _j = _list find _ctrl;
if (_j != -1) then { _list deleteAt _j };

_ctrl setVariable ["RC_note", []];       // stop its KillFocus from acting again
ctrlDelete _ctrl;

true
