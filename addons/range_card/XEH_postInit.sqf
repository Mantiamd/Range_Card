#include "script_component.hpp"

// Runs once per client (clientInit). Loads saved pages, registers the
// handover events and adds the ACE interactions:
//   Self-Interaction  > Open Range Card
//   Interact (on another player) > Range Card > Give Copy > Page n
//                                             > Hand Over > Page n
// Inheritance = true so every human (any CAManBase descendant) gets them.

#define RC_ICON "\range_card\data\icon_ca.paa"

if (!hasInterface) exitWith {};                 // headless clients: nothing to do

// Load this player's saved pages (profileNamespace) into RC_pages.
call RC_fnc_loadPages;
RC_pendingTransfers = createHashMap;

// Handover events (see script_component.hpp for the protocol).
[RC_EVT_RECEIVE, { _this call RC_fnc_onReceivePage }] call CBA_fnc_addEventHandler;
[RC_EVT_RESULT,  { _this call RC_fnc_onPageResult  }] call CBA_fnc_addEventHandler;

// --- Self: open the card ----------------------------------------------------
private _open = [
    "RC_OpenRangeCard",
    localize "STR_RC_OpenRangeCard",
    RC_ICON,
    { [] call RC_fnc_openRangeCard },
    { alive ACE_player && {[ACE_player] call RC_fnc_hasCard} }
] call ace_interact_menu_fnc_createAction;
["CAManBase", 1, ["ACE_SelfActions"], _open, true] call ace_interact_menu_fnc_addActionToClass;

// --- On another player: give a copy / hand over a page -----------------------
// Both players must carry a range card; the receiver re-checks on arrival.
private _giveParent = [
    "RC_GivePage",
    localize "STR_RC_RangeCard_Name",
    RC_ICON,
    {},
    {
        params ["_target", "_player"];
        _target != _player && {alive _target} && {isPlayer _target}
        && {[_player] call RC_fnc_hasCard} && {[_target] call RC_fnc_hasCard}
    }
] call ace_interact_menu_fnc_createAction;
["CAManBase", 0, ["ACE_MainActions"], _giveParent, true] call ace_interact_menu_fnc_addActionToClass;

// One child per page, generated when the menu opens. _params = [isMove].
private _pageChildren = {
    params ["_target", "_player", "_params"];
    _params params ["_isMove"];
    private _out = [];
    {
        private _action = [
            format ["RC_Page_%1", _forEachIndex],
            [_forEachIndex] call RC_fnc_pageLabel,
            "",
            {
                params ["_target", "_player", "_params"];
                _params params ["_index", "_isMove"];
                [_target, _index, _isMove] call RC_fnc_sendPage;
            },
            { true },
            {},
            [_forEachIndex, _isMove]
        ] call ace_interact_menu_fnc_createAction;
        _out pushBack [_action, [], _target];
    } forEach RC_pages;
    _out
};

private _giveCopy = [
    "RC_GiveCopy", localize "STR_RC_GiveCopy", "", {}, { true }, _pageChildren, [false]
] call ace_interact_menu_fnc_createAction;
["CAManBase", 0, ["ACE_MainActions", "RC_GivePage"], _giveCopy, true] call ace_interact_menu_fnc_addActionToClass;

private _handOver = [
    "RC_HandOver", localize "STR_RC_HandOver", "", {}, { true }, _pageChildren, [true]
] call ace_interact_menu_fnc_createAction;
["CAManBase", 0, ["ACE_MainActions", "RC_GivePage"], _handOver, true] call ace_interact_menu_fnc_addActionToClass;
