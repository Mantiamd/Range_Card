#include "..\script_component.hpp"

// CBA event handler (RC_EVT_RECEIVE), runs on the RECEIVING player's
// machine. Validates the incoming page, appends it as a new page, saves,
// and always answers the sender with RC_EVT_RESULT so it can finish (or
// abandon) a handover.
// Params: [page, senderName, senderUnit, transferId, isMove]

params ["_page", ["_senderName", "", [""]], ["_sender", objNull, [objNull]], ["_transferId", "", [""]], ["_isMove", false, [false]]];

if (!hasInterface) exitWith {};

private _reply = {
    params ["_ok", "_reason"];
    if (!isNull _sender) then {
        [RC_EVT_RESULT, [_transferId, _ok, _reason, name player], _sender] call CBA_fnc_targetEvent;
    };
};

if (isNil "RC_pages") then { call RC_fnc_loadPages };

if !([player] call RC_fnc_hasCard) exitWith { [false, "nocard"] call _reply };
if (count RC_pages >= RC_MAX_PAGES) exitWith {
    [false, "full"] call _reply;
    hint format [localize "STR_RC_ReceiveFull", _senderName, RC_MAX_PAGES];
};

private _clean = [_page] call RC_fnc_sanitizePage;
if (_clean isEqualTo []) exitWith { [false, "invalid"] call _reply };

// Always a fresh id: the page is now an independent page of this player
// (e.g. two copies of the same page must not share an id).
_clean set [0, (call RC_fnc_createPage) select 0];

RC_pages pushBack _clean;
call RC_fnc_savePages;

// Card open: the shown page is unchanged, just refresh "Page n / total".
private _display = findDisplay IDD_RC_DIALOG;
if (!isNull _display) then { [_display] call RC_fnc_updatePageControls };

[true, ""] call _reply;

hint format [
    localize (["STR_RC_ReceivedCopy", "STR_RC_ReceivedHandover"] select _isMove),
    _senderName,
    [count RC_pages - 1] call RC_fnc_pageLabel
];
