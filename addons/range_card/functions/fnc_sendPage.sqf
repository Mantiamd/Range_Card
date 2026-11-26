#include "..\script_component.hpp"

// Sends one of the local player's pages to another player.
//   isMove = false  "Give Copy": sender keeps the page.
//   isMove = true   "Hand Over": sender's page is deleted once the receiver
//                   confirms it was stored (see fnc_onPageResult).
// Called from the ACE interaction on the other player.
// Params: [targetUnit, pageIndex, isMove]

params [["_target", objNull, [objNull]], ["_index", 0, [0]], ["_isMove", false, [false]]];

if (isNull _target || {!alive _target}) exitWith { false };
if (_index < 0 || {_index >= count RC_pages}) exitWith { false };

// Make sure the page being sent has the latest edits if the card is open.
private _display = findDisplay IDD_RC_DIALOG;
if (!isNull _display) then {
    [_display] call RC_fnc_finishStroke;
    [_display] call RC_fnc_storeCells;
};

if (isNil "RC_pendingTransfers") then { RC_pendingTransfers = createHashMap };

private _page   = +(RC_pages select _index);        // deep copy
private _pageId = _page select 0;

// Don't hand over the same page twice while the first transfer is pending
// (the receiver would end up with two copies).
if (_isMove && {(values RC_pendingTransfers) findIf { (_x select 0) == _pageId && {_x select 1} } != -1}) exitWith {
    hint localize "STR_RC_TransferPending";
    false
};

private _transferId = format ["%1-%2-%3", getPlayerUID player, floor random 1e6, floor (diag_tickTime * 1000)];
private _targetName = name _target;
RC_pendingTransfers set [_transferId, [_pageId, _isMove, _targetName, [_index] call RC_fnc_pageLabel]];

[RC_EVT_RECEIVE, [_page, name player, player, _transferId, _isMove], _target] call CBA_fnc_targetEvent;

hint format [localize "STR_RC_Sending", [_index] call RC_fnc_pageLabel, _targetName];

// Timeout: no answer means nothing happened on the sender's side. A handed-
// over page is NOT deleted, so at worst both players have it.
[{
    params ["_transferId"];
    if (_transferId in RC_pendingTransfers) then {
        private _info = RC_pendingTransfers get _transferId;
        RC_pendingTransfers deleteAt _transferId;
        hint format [localize "STR_RC_NoResponse", _info select 2];
    };
}, [_transferId], RC_TRANSFER_TIMEOUT] call CBA_fnc_waitAndExecute;

true
