// Range Card dialog.
//
// Layout: a dimmed fullscreen backdrop, the range card image centred and
// letterboxed into 80% of the safe zone, and a canvas group of the exact
// same rect stacked on top to receive mouse input and host pen segments.
// Toolbar buttons sit just above the top-right corner of the image.
//
// Positions use safeZone* so the layout survives arbitrary aspect ratios /
// UI sizes without having to know them in advance.

// Image rect: PLACEHOLDER values. Overwritten at runtime by fnc_openRangeCard
// so the background/canvas/capture end up with a visual aspect that matches
// the source .paa on the current monitor (safeZone alone can't express that).
// Kept here so the dialog is still layout-sane before the SQF resize runs.
#define RC_IMG_X    (safeZoneX + safeZoneW * 0.10)
#define RC_IMG_Y    (safeZoneY + safeZoneH * 0.12)
#define RC_IMG_W    (safeZoneW * 0.80)
#define RC_IMG_H    (safeZoneH * 0.80)

// Form-relative helpers (RETRO_Fire_Support pattern). Cell classes in
// RscRangeCard_cells.hpp use these for their placeholder positions, but the
// authoritative runtime positions come from the _cells table in
// fnc_openRangeCard.sqf so they follow the aspect-corrected rect.
#define FX(pct)     (RC_IMG_X + (pct) * RC_IMG_W)
#define FY(pct)     (RC_IMG_Y + (pct) * RC_IMG_H)
#define FW(pct)     ((pct) * RC_IMG_W)
#define FH(pct)     ((pct) * RC_IMG_H)

#define RC_BTN_W    (safeZoneW * 0.06)
#define RC_BTN_H    (safeZoneH * 0.04)
#define RC_BTN_GAP  (safeZoneW * 0.005)

class RC_RangeCardDialog {
    idd = IDD_RC_DIALOG;
    movingEnable = 0;
    enableSimulation = 1;
    // Mouse handlers and canvas state are wired in SQF right after createDialog
    // returns (see fnc_openRangeCard.sqf) so every callable stays in SQF.

    class controlsBackground {
        // Dim the world so the card reads well against any environment.
        class RC_Backdrop: RC_RscText {
            idc = -1;
            x = safeZoneX; y = safeZoneY;
            w = safeZoneW; h = safeZoneH;
            colorBackground[] = { 0, 0, 0, 0.75 };
        };

        // Range card background image.
        class RC_Background: RC_RscPicture {
            idc = IDC_RC_BG;
            text = "\range_card\data\range_card_bg.paa";
            x = RC_IMG_X; y = RC_IMG_Y;
            w = RC_IMG_W; h = RC_IMG_H;
        };
    };

    class controls {
        // Canvas: transparent group that hosts all pen segments as children.
        // Sits directly on top of the background image. Mouse events are
        // handled at display level (see fnc_openRangeCard.sqf) so no
        // dedicated capture control is stacked on top.
        class RC_Canvas: RC_RscControlsGroupNoScrollbars {
            idc = IDC_RC_CANVAS;
            x = RC_IMG_X; y = RC_IMG_Y;
            w = RC_IMG_W; h = RC_IMG_H;
            class controls {};      // populated at runtime by fnc_onDrawMove
        };

        // Pen swatches: a frame (declared first so it renders behind) and a
        // solid-colour button inset inside it. fnc_setPen turns the selected
        // frame white. Positions are placeholders; fnc_openRangeCard lays the
        // whole toolbar out centred above the card.
        class RC_PenFrameBlack: RC_RscText {
            idc = IDC_RC_PEN_FRAME_BLACK;
            colorBackground[] = { 0.3, 0.3, 0.3, 1 };
        };
        class RC_PenFrameGrey: RC_PenFrameBlack { idc = IDC_RC_PEN_FRAME_GREY; };
        class RC_PenFrameRed:  RC_PenFrameBlack { idc = IDC_RC_PEN_FRAME_RED; };

        class RC_PenBlack: RC_RscPenSwatch {
            idc = IDC_RC_PEN_BLACK;
            tooltip = "$STR_RC_PenBlack";
            action = "[0] call RC_fnc_setPen";
            colorBackground[] = { RC_PEN_BLACK };
            colorBackgroundActive[] = { RC_PEN_BLACK };
            colorFocused[] = { RC_PEN_BLACK };
        };
        class RC_PenGrey: RC_RscPenSwatch {
            idc = IDC_RC_PEN_GREY;
            tooltip = "$STR_RC_PenGrey";
            action = "[1] call RC_fnc_setPen";
            colorBackground[] = { RC_PEN_GREY };
            colorBackgroundActive[] = { RC_PEN_GREY };
            colorFocused[] = { RC_PEN_GREY };
        };
        class RC_PenRed: RC_RscPenSwatch {
            idc = IDC_RC_PEN_RED;
            tooltip = "$STR_RC_PenRed";
            action = "[2] call RC_fnc_setPen";
            colorBackground[] = { RC_PEN_RED };
            colorBackgroundActive[] = { RC_PEN_RED };
            colorFocused[] = { RC_PEN_RED };
        };

        // Tool selector (Pen / Line): frame behind, button inset, same
        // pattern as the pen swatches. fnc_setTool turns the selected
        // frame white.
        class RC_ToolFramePen: RC_PenFrameBlack { idc = IDC_RC_TOOL_FRAME_PEN; };
        class RC_ToolFrameLine: RC_PenFrameBlack { idc = IDC_RC_TOOL_FRAME_LINE; };
        class RC_ToolPen: RC_RscButton {
            idc = IDC_RC_TOOL_PEN;
            text = "$STR_RC_ToolPen";
            tooltip = "$STR_RC_ToolPenTip";
            action = "[0] call RC_fnc_setTool";
            offsetX = 0; offsetY = 0; offsetPressedX = 0; offsetPressedY = 0;
        };
        class RC_ToolLine: RC_ToolPen {
            idc = IDC_RC_TOOL_LINE;
            text = "$STR_RC_ToolLine";
            tooltip = "$STR_RC_ToolLineTip";
            action = "[1] call RC_fnc_setTool";
        };
        class RC_ToolFrameText: RC_PenFrameBlack { idc = IDC_RC_TOOL_FRAME_TEXT; };
        class RC_ToolText: RC_ToolPen {
            idc = IDC_RC_TOOL_TEXT;
            text = "$STR_RC_ToolText";
            tooltip = "$STR_RC_ToolTextTip";
            action = "[3] call RC_fnc_setTool";
        };
        class RC_ToolFrameErase: RC_PenFrameBlack { idc = IDC_RC_TOOL_FRAME_ERASE; };
        class RC_ToolErase: RC_ToolPen {
            idc = IDC_RC_TOOL_ERASE;
            text = "$STR_RC_ToolErase";
            tooltip = "$STR_RC_ToolEraseTip";
            action = "[2] call RC_fnc_setTool";
        };

        // Eraser outline: a square frame the size of the eraser that follows
        // the mouse in Erase mode (fnc_updateEraserCursor). Declared after
        // the canvas so it draws on top of the ink. Static: takes no input.
        class RC_EraserCursor: RC_RscText {
            idc = IDC_RC_ERASER_CURSOR;
            style = 64;                     // ST_FRAME
            colorText[] = { 0.15, 0.15, 0.15, 1 };
            sizeEx = 0.01;
            x = 0; y = 0; w = 0.01; h = 0.01;
            show = 0;
        };

        // Toolbar buttons. Positions here are placeholder; fnc_openRangeCard
        // centres the whole toolbar above the card at runtime.
        // Order left-to-right: [pens]  Undo | Clear | Close.
        class RC_UndoButton: RC_RscButton {
            idc = IDC_RC_UNDO;
            text = "$STR_RC_Undo";
            x = RC_IMG_X + RC_IMG_W - (3 * RC_BTN_W + 2 * RC_BTN_GAP);
            y = RC_IMG_Y - RC_BTN_H - RC_BTN_GAP;
            w = RC_BTN_W; h = RC_BTN_H;
            action = "[] call RC_fnc_undo";
        };
        class RC_ClearButton: RC_RscButton {
            idc = IDC_RC_CLEAR;
            text = "$STR_RC_Clear";
            tooltip = "$STR_RC_ClearTip";
            x = RC_IMG_X + RC_IMG_W - (2 * RC_BTN_W + RC_BTN_GAP);
            y = RC_IMG_Y - RC_BTN_H - RC_BTN_GAP;
            w = RC_BTN_W; h = RC_BTN_H;
            action = "[] call RC_fnc_clear";
        };
        class RC_CloseButton: RC_RscButton {
            idc = IDC_RC_CLOSE;
            text = "$STR_RC_Close";
            x = RC_IMG_X + RC_IMG_W - RC_BTN_W;
            y = RC_IMG_Y - RC_BTN_H - RC_BTN_GAP;
            w = RC_BTN_W; h = RC_BTN_H;
            action = "closeDialog 0";
        };

        // Page controls, centred below the card at runtime:
        //   [<]  Page n / total  [>]     [New Page] [Delete Page]
        class RC_PagePrev: RC_RscButton {
            idc = IDC_RC_PAGE_PREV;
            text = "<";
            tooltip = "$STR_RC_PrevPage";
            action = "[-1] call RC_fnc_changePage";
        };
        class RC_PageLabel: RC_RscText {
            idc = IDC_RC_PAGE_LABEL;
            style = ST_CENTER;
            sizeEx = 0.035;
            text = "";
            colorBackground[] = { 0.1, 0.1, 0.1, 0.85 };
        };
        class RC_PageNext: RC_RscButton {
            idc = IDC_RC_PAGE_NEXT;
            text = ">";
            tooltip = "$STR_RC_NextPage";
            action = "[1] call RC_fnc_changePage";
        };
        class RC_PageNew: RC_RscButton {
            idc = IDC_RC_PAGE_NEW;
            text = "$STR_RC_NewPage";
            action = "[] call RC_fnc_newPage";
        };
        class RC_PageDelete: RC_RscButton {
            idc = IDC_RC_PAGE_DELETE;
            text = "$STR_RC_DeletePage";
            tooltip = "$STR_RC_DeletePageTip";
            action = "[] call RC_fnc_deletePage";
        };

        // Debug cursor readout. Placeholder rect; fnc_openRangeCard.sqf
        // repositions this into the top-left of the safe zone at runtime.
        // Prints live card-fraction coordinates of the mouse; used to place
        // new cells without any nudge/edit UI.
        class RC_CursorReadout: RC_RscText {
            idc = IDC_RC_CURSOR_READOUT;
            x = safeZoneX; y = safeZoneY;
            w = safeZoneW * 0.14; h = safeZoneH * 0.035;
            text = "FX=---  FY=---";
            colorText[] = { 1, 1, 0, 1 };
            colorBackground[] = { 0, 0, 0, 0.7 };
            sizeEx = 0.028;
        };

        // Editable cells overlaid on the card. Positions here are placeholder;
        // the authoritative runtime positions live in fnc_openRangeCard.sqf.
        #include "RscRangeCard_cells.hpp"
    };
};
