#include "..\script_component.hpp"

// CBA event handler (RC_EVT_RESULT), runs on the SENDING player's machine
// when the receiver answers. On success of a handover, deletes the sender's
// page (found by id, so it survives pages being added/removed meanwhile).
// Params: [transferId, ok, reason, receiverName]

params [["_transferId", "", [""]], ["_ok", false, [false]], ["_reason", "", [""]], ["_receiverName", "", [""]]];

if (isNil "RC_pendingTransfers" || {!(_transferId in RC_pendingTransfers)}) exitWith {};   // unknown or timed out

(RC_pendingTransfers get _transferId) params ["_pageId", "_isMove", "", "_label"];
RC_pendingTransfers deleteAt _transferId;

if (!_ok) exitWith {
    private _key = switch (_reason) do {
        case "full":   { "STR_RC_FailFull" };
        case "nocard": { "STR_RC_FailNoCard" };
        default        { "STR_RC_FailInvalid" };
    };
    hint format [localize _key, _receiverName, RC_MAX_PAGES];
};

if (!_isMove) exitWith {
    hint format [localize "STR_RC_GaveCopy", _label, _receiverName];
};

// Handover confirmed: remove our page.
private _index = RC_pages findIf { (_x select 0) == _pageId };
if (_index == -1) exitWith {
    hint format [localize "STR_RC_HandedOver", _label, _receiverName];
};

private _display = findDisplay IDD_RC_DIALOG;
if (!isNull _display) then {
    [_display] call RC_fnc_finishStroke;
    [_display] call RC_fnc_storeCells;
};

RC_pages deleteAt _index;
if (RC_pages isEqualTo []) then { RC_pages pushBack (call RC_fnc_createPage) };
if (_index < RC_pageIndex) then { RC_pageIndex = RC_pageIndex - 1 };
RC_pageIndex = (RC_pageIndex max 0) min (count RC_pages - 1);

call RC_fnc_savePages;
if (!isNull _display) then { [_display] call RC_fnc_renderPage };

hint format [localize "STR_RC_HandedOver", _label, _receiverName];
