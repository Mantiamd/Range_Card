#include "..\script_component.hpp"

// Entry point invoked from the ACE3 Self-Interaction action.
// Creates the dialog, initialises drawing state, and attaches mouse handlers
// at the display level so they fire reliably regardless of which control is
// under the cursor (edits, buttons, or spawned pen segments).

if (!hasInterface) exitWith { false };
if (!isNull findDisplay IDD_RC_DIALOG) exitWith { false };            // already open
if (isNil "RC_pages") then { call RC_fnc_loadPages };                 // postInit normally does this
if (!createDialog "RC_RangeCardDialog") exitWith { false };

private _display = findDisplay IDD_RC_DIALOG;
private _canvas  = _display displayCtrl IDC_RC_CANVAS;

// Runtime aspect fix: RscPicture stretches to fill its rect, so we resize
// background + canvas to a rect whose *visual* aspect matches the source
// texture on the current monitor.
//
// _aspectDiv converts "visual width" into UI width: a rect is visually
// square when w = h / _aspectDiv. UI units are not square pixels: one
// horizontal unit spans screenW/safezoneW pixels and one vertical unit
// spans screenH/safezoneH pixels, so
//     _aspectDiv = (screenW/screenH) * safezoneH / safezoneW
// (typically 4/3 for any monitor). Dividing by the raw pixel aspect alone,
// as before, made the card ~25% too narrow on 16:9 (range rings rendered
// as tall ovals).
// Change _srcAspect (width / height of the .paa) if the texture changes.
private _res = getResolution;
private _screenAspect = ((_res select 0) / ((_res select 1) max 1)) max 0.1;
private _aspectDiv    = (_screenAspect * safezoneH / safezoneW) max 0.1;
private _srcAspect    = 1.0;                                // 512x512 source
private _cardH = safezoneH * 0.85;
private _cardW = _cardH * _srcAspect / _aspectDiv;
private _cardX = safezoneX + (safezoneW - _cardW) / 2;
private _cardY = safezoneY + safezoneH * 0.075;

private _bg = _display displayCtrl IDC_RC_BG;
{
    _x ctrlSetPosition [_cardX, _cardY, _cardW, _cardH];
    _x ctrlCommit 0;
} forEach [_bg, _canvas];

// ------------------------------------------------------------------
// Toolbar: one row centred above the card (the paper is centred in the
// texture, so the card centre is the paper centre).
// Left-to-right: [Black][Grey][Red]   [Pen][Line][Erase][Text]   [Undo][Clear][Close]
// Swatches are visually square and sit in slightly larger frames; the
// selected pen's / tool's frame is white (see fnc_setPen, fnc_setTool).
// ------------------------------------------------------------------
private _btnW   = safezoneW * 0.06;
private _btnH   = safezoneH * 0.04;
private _btnGap = safezoneW * 0.005;
private _groupGap = _btnGap * 4;                    // between button groups
private _btnY   = _cardY - _btnH - _btnGap;
private _toolW  = safezoneW * 0.045;

private _swH = _btnH;                               // frame size (visual square)
private _swW = _swH / _aspectDiv;
private _bdH = _swH * 0.12;                         // frame border thickness
private _bdW = _bdH / _aspectDiv;

private _toolButtons = RC_TOOL_BUTTONS;
private _toolFrames  = RC_TOOL_FRAMES;
private _nTools = count _toolButtons;
private _rowW = 3 * _swW + 2 * _btnGap + _groupGap
              + _nTools * _toolW + (_nTools - 1) * _btnGap + _groupGap
              + 3 * _btnW + 2 * _btnGap;
private _rowX = _cardX + (_cardW - _rowW) / 2;

private _swatches = RC_PEN_SWATCHES;
private _frames   = RC_PEN_FRAMES;
for "_i" from 0 to 2 do {
    private _fx = _rowX + _i * (_swW + _btnGap);
    private _frame  = _display displayCtrl (_frames select _i);
    private _swatch = _display displayCtrl (_swatches select _i);
    _frame  ctrlSetPosition [_fx, _btnY, _swW, _swH];
    _swatch ctrlSetPosition [_fx + _bdW, _btnY + _bdH, _swW - 2 * _bdW, _swH - 2 * _bdH];
    _frame ctrlCommit 0;
    _swatch ctrlCommit 0;
};

// Tool selector: frame + inset button, like the swatches.
private _toolX = _rowX + 3 * _swW + 2 * _btnGap + _groupGap;
for "_i" from 0 to (_nTools - 1) do {
    private _tx = _toolX + _i * (_toolW + _btnGap);
    private _frame = _display displayCtrl (_toolFrames select _i);
    private _btn   = _display displayCtrl (_toolButtons select _i);
    _frame ctrlSetPosition [_tx, _btnY, _toolW, _btnH];
    _btn   ctrlSetPosition [_tx + _bdW, _btnY + _bdH, _toolW - 2 * _bdW, _btnH - 2 * _bdH];
    _frame ctrlCommit 0;
    _btn ctrlCommit 0;
};

private _btnX = _toolX + _nTools * _toolW + (_nTools - 1) * _btnGap + _groupGap;
{
    private _btn = _display displayCtrl _x;
    _btn ctrlSetPosition [_btnX + _forEachIndex * (_btnW + _btnGap), _btnY, _btnW, _btnH];
    _btn ctrlCommit 0;
} forEach [IDC_RC_UNDO, IDC_RC_CLEAR, IDC_RC_CLOSE];

// Highlight the current pen (default black; saved with the pages) and tool
// (default pen; remembered for the mission).
[missionNamespace getVariable ["RC_penIndex", 0]] call RC_fnc_setPen;
[missionNamespace getVariable ["RC_tool", 0]] call RC_fnc_setTool;

// ------------------------------------------------------------------
// Page row, centred below the card:
//   [<]  Page n / total  [>]     [New Page] [Delete Page]
// ------------------------------------------------------------------
private _pageY    = _cardY + _cardH + _btnGap;
private _arrowW   = _btnH / _aspectDiv;             // visually square
private _labelW   = safezoneW * 0.07;
private _pageBtnW = safezoneW * 0.07;
private _row2W = 2 * _arrowW + _labelW + 2 * _btnGap + _groupGap + 2 * _pageBtnW + _btnGap;
private _px = _cardX + (_cardW - _row2W) / 2;
{
    _x params ["_idc", "_w", "_gapAfter"];
    private _ctrl = _display displayCtrl _idc;
    _ctrl ctrlSetPosition [_px, _pageY, _w, _btnH];
    _ctrl ctrlCommit 0;
    _px = _px + _w + _gapAfter;
} forEach [
    [IDC_RC_PAGE_PREV,   _arrowW,   _btnGap],
    [IDC_RC_PAGE_LABEL,  _labelW,   _btnGap],
    [IDC_RC_PAGE_NEXT,   _arrowW,   _groupGap],
    [IDC_RC_PAGE_NEW,    _pageBtnW, _btnGap],
    [IDC_RC_PAGE_DELETE, _pageBtnW, 0]
];

// ------------------------------------------------------------------
// Form cells (SQD/PLT/CO, data section, table, remarks) from RC_cellDefs
// (XEH_preInit.sqf): [idc, class, xPct, yPct, wPct, hPct, maxChars] in card
// fractions. SQD/PLT/CO exist in the dialog config; the rest are created
// here. Font height is fitted to each box (Remarks holds two lines).
// ------------------------------------------------------------------
{
    _x params ["_idc", "_class", "_xp", "_yp", "_wp", "_hp"];
    private _cell = _display displayCtrl _idc;
    if (isNull _cell) then { _cell = _display ctrlCreate [_class, _idc] };
    private _h = _hp * _cardH;
    _cell ctrlSetPosition [_cardX + _xp * _cardW, _cardY + _yp * _cardH, _wp * _cardW, _h];
    _cell ctrlSetFontHeight ([_h * 0.85, _h * 0.45] select (_class == "RC_Cell_Remarks"));
    _cell ctrlCommit 0;
} forEach RC_cellDefs;

// Per-dialog drawing state lives on the display and dies with it. The page
// DATA (strokes as points, cell text) lives in RC_pages so it can be saved;
// see script_component.hpp. RC_strokeCtrls holds the controls of each
// stroke on the shown page, index-aligned with that page's strokes.
_display setVariable ["RC_strokeCtrls",   []];
_display setVariable ["RC_currentStroke", []];
_display setVariable ["RC_currentCtrls",  []];
_display setVariable ["RC_lastPoint",     [0, 0]];
_display setVariable ["RC_drawing",       false];

// Cache the card rect + cell rects + screen aspect on the display so draw
// handlers can hit-test in O(1) without recomputing anything per event.
// Screen aspect is used by fnc_onDrawMove to size each pen dot so it renders
// visually square regardless of monitor aspect. Cell rects are used for the
// "click landed on an edit box" check (no drawing there).
_display setVariable ["RC_cardRect",     [_cardX, _cardY, _cardW, _cardH]];
_display setVariable ["RC_aspectDiv",    _aspectDiv];
_display setVariable ["RC_cellRects", RC_CELL_IDCS apply { ctrlPosition (_display displayCtrl _x) }];

// Draw the current page (needs RC_cardRect / RC_aspectDiv cached above).
[_display] call RC_fnc_renderPage;

// Keep typed cell text in the page data as it changes, and again when a
// cell loses focus, so nothing typed is lost however the card is closed.
{
    private _cell = _display displayCtrl _x;
    _cell ctrlAddEventHandler ["EditChanged", { [ctrlParent (_this select 0)] call RC_fnc_storeCells; false }];
    _cell ctrlAddEventHandler ["KillFocus",   {
        (_this select 0) ctrlSetBackgroundColor RC_EDIT_IDLE_BG;
        [ctrlParent (_this select 0)] call RC_fnc_storeCells;
        false
    }];
    // Borderless + transparent: tint the box only while typing in it.
    _cell ctrlAddEventHandler ["SetFocus", { (_this select 0) ctrlSetBackgroundColor RC_EDIT_FOCUS_BG; false }];
} forEach RC_CELL_IDCS;

// ------------------------------------------------------------------
// Debug cursor readout (RETRO_Fire_Support pattern). Hidden by default.
// To show it, run in the debug console BEFORE opening the card:
//     RC_debug = true;
// It prints live card-fraction coordinates of the mouse (hover over a
// printed slot, read FX/FY, paste into the _cells table above) plus the
// LMB / drawing state for testing stroke handling.
// ------------------------------------------------------------------
private _readout = _display displayCtrl IDC_RC_CURSOR_READOUT;
if !(missionNamespace getVariable ["RC_debug", false]) then {
    _readout ctrlShow false;
} else {
_readout ctrlSetPosition [
    safezoneX + safezoneW * 0.01,
    safezoneY + safezoneH * 0.005,
    safezoneW * 0.30,
    safezoneH * 0.035
];
_readout ctrlSetBackgroundColor [0, 0, 0, 0.7];
_readout ctrlSetTextColor [1, 1, 0, 1];
_readout ctrlSetText "FX=---  FY=---";
_readout ctrlCommit 0;

// PFH runs every frame; cheap enough (one getMousePosition + a format call).
// Prints "---" when the cursor is outside the card so it's obvious when a
// reading is invalid. Self-terminates if the dialog is gone.
private _pfhId = [{
    params ["_args", "_id"];
    _args params ["_disp"];
    if (isNull _disp) exitWith {
        [_id] call CBA_fnc_removePerFrameHandler;
    };
    private _txt = _disp displayCtrl IDC_RC_CURSOR_READOUT;
    if (isNull _txt) exitWith {};
    (_disp getVariable ["RC_cardRect", [0, 0, 1, 1]]) params ["_cx", "_cy", "_cw", "_ch"];
    getMousePosition params ["_mx", "_my"];
    private _nx = (_mx - _cx) / _cw;
    private _ny = (_my - _cy) / _ch;
    private _nxs = if (_nx >= -0.1 && _nx <= 1.1) then { _nx toFixed 3 } else { "---" };
    private _nys = if (_ny >= -0.1 && _ny <= 1.1) then { _ny toFixed 3 } else { "---" };
    // TEST (stage 1): live LMB state from inputMouse and our drawing flag.
    // Expect LMB=0 when released, non-zero while held, DRAW=1 only mid-stroke.
    _txt ctrlSetText format [
        "FX=%1  FY=%2  LMB=%3  DRAW=%4",
        _nxs, _nys, inputMouse 0,
        [0, 1] select (_disp getVariable ["RC_drawing", false])
    ];
}, 0, [_display]] call CBA_fnc_addPerFrameHandler;
_display setVariable ["RC_cursorPFH", _pfhId];
};  // end RC_debug

// Display-level mouse events. MouseButtonUp can be silently consumed when
// the release happens over a control that captures input (RscEdit cells,
// buttons). Three layers make sure a stroke always ends:
//   1. display MouseButtonUp      (normal path)
//   2. control MouseButtonUp on every cell/button below (catches the
//      release those controls would otherwise swallow)
//   3. fnc_onDrawMove checks inputMouse and ends the stroke if LMB is up
// All three funnel into RC_fnc_finishStroke, which is idempotent.
_display displayAddEventHandler ["MouseButtonDown", { _this call RC_fnc_onDrawStart }];
_display displayAddEventHandler ["MouseMoving",     {
    [_this select 0] call RC_fnc_updateEraserCursor;
    _this call RC_fnc_onDrawMove
}];
_display displayAddEventHandler ["MouseButtonUp",   { _this call RC_fnc_onDrawEnd   }];

// Shift tracking for the line tool's angle snap. Re-running onDrawMove
// re-snaps the preview immediately, without needing a mouse move. Returning
// false lets the key through (cells still receive typing).
// DIK codes: 42 = left Shift, 54 = right Shift.
_display setVariable ["RC_shift", false];
_display displayAddEventHandler ["KeyDown", {
    params ["_disp", "_key"];
    if (_key in [42, 54] && {!(_disp getVariable ["RC_shift", false])}) then {
        _disp setVariable ["RC_shift", true];
        [_disp] call RC_fnc_onDrawMove;
    };
    false
}];
_display displayAddEventHandler ["KeyUp", {
    params ["_disp", "_key"];
    if (_key in [42, 54]) then {
        _disp setVariable ["RC_shift", false];
        [_disp] call RC_fnc_onDrawMove;
    };
    false
}];

{
    (_display displayCtrl _x) ctrlAddEventHandler ["MouseButtonUp", {
        params ["_ctrl", "_button"];
        if (_button == 0) then { [ctrlParent _ctrl] call RC_fnc_finishStroke };
        false
    }];
} forEach (
    [IDC_RC_UNDO, IDC_RC_CLEAR, IDC_RC_CLOSE] + RC_PEN_SWATCHES + RC_TOOL_BUTTONS + RC_CELL_IDCS +
    [IDC_RC_PAGE_PREV, IDC_RC_PAGE_NEXT, IDC_RC_PAGE_NEW, IDC_RC_PAGE_DELETE]
);

// On close (Close button, Escape, or anything else): commit the half-drawn
// stroke and cell text, save to the profile, and kill the readout PFH so
// it doesn't leak per open.
_display displayAddEventHandler ["Unload", {
    params ["_disp"];
    [_disp] call RC_fnc_finishStroke;
    [_disp] call RC_fnc_storeCells;
    call RC_fnc_savePages;

    private _pfh = _disp getVariable ["RC_cursorPFH", -1];
    if (typeName _pfh == "SCALAR" && {_pfh >= 0}) then {
        [_pfh] call CBA_fnc_removePerFrameHandler;
    };
    _disp setVariable ["RC_cursorPFH", -1];
}];

true
