#include "..\script_component.hpp"

// Short human label for a page, used in the ACE give/hand-over menus and
// hints: "Page 2" or, if any cells are filled, "Page 2 (1 / 3 / A)".
// Params: [pageIndex]

params [["_index", 0, [0]]];

private _page = RC_pages param [_index, []];
if (_page isEqualTo []) exitWith { "" };

private _label = format [localize "STR_RC_PageN", _index + 1];
// Only SQD / PLT / CO (cells 0-2) go in the label; the rest is form data.
private _filled = ((_page select 1) select [0, 3]) select { _x != "" };
if !(_filled isEqualTo []) then {
    _label = _label + " (" + (_filled joinString " / ") + ")";
};

_label
