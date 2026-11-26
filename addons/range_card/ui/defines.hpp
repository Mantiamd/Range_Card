// Minimal set of base UI class definitions used by RscRangeCard.hpp.
// Kept local to the addon so we don't inherit surprises from mission or mod
// overrides of the vanilla Rsc* classes.

#define ST_LEFT     0x00
#define ST_CENTER   0x02
#define ST_MULTI    0x10
#define ST_PICTURE  0x30

#define FONT_DEFAULT "PuristaMedium"

class RC_RscText {
    type = 0;
    idc = -1;
    style = ST_LEFT;
    colorBackground[] = { 0, 0, 0, 0 };
    colorText[] = { 1, 1, 1, 1 };
    text = "";
    font = FONT_DEFAULT;
    sizeEx = 0.04;
    shadow = 0;
    x = 0; y = 0; w = 0.1; h = 0.04;
};

class RC_RscPicture: RC_RscText {
    type = 0;
    style = ST_PICTURE;
    colorText[] = { 1, 1, 1, 1 };
    colorBackground[] = { 0, 0, 0, 0 };
    text = "";
};

class RC_RscButton {
    type = 1;
    idc = -1;
    style = ST_CENTER;
    default = 0;
    font = FONT_DEFAULT;
    sizeEx = 0.035;
    text = "";
    action = "";
    // Two-tone: dark idle, brighter on focus/press so the toolbar reads clearly
    // against the range card background regardless of the supplied image.
    colorText[] = { 1, 1, 1, 1 };
    colorFocused[] = { 1, 1, 1, 1 };
    colorDisabled[] = { 0.4, 0.4, 0.4, 1 };
    colorBackground[] = { 0.1, 0.1, 0.1, 0.85 };
    colorBackgroundDisabled[] = { 0.1, 0.1, 0.1, 0.5 };
    colorBackgroundActive[] = { 0.25, 0.25, 0.25, 0.95 };
    offsetX = 0.003;
    offsetY = 0.003;
    offsetPressedX = 0.002;
    offsetPressedY = 0.002;
    colorShadow[] = { 0, 0, 0, 0.5 };
    colorBorder[] = { 0, 0, 0, 1 };
    borderSize = 0;
    soundEnter[] = { "", 0.1, 1 };
    soundPush[]  = { "", 0.1, 1 };
    soundClick[] = { "\A3\ui_f\data\sound\RscButton\soundClick", 0.1, 1 };
    soundEscape[] = { "", 0.1, 1 };
    x = 0; y = 0; w = 0.1; h = 0.04;
};

// Plain solid-colour button used for the pen swatches. No text, no shadow,
// no press offset, so it reads as a flat colour chip. Each swatch class sets
// its colour into colorBackground / colorBackgroundActive / colorFocused so
// hover and focus don't change its colour.
class RC_RscPenSwatch: RC_RscButton {
    text = "";
    offsetX = 0;
    offsetY = 0;
    offsetPressedX = 0;
    offsetPressedY = 0;
    colorShadow[] = { 0, 0, 0, 0 };
    soundClick[] = { "", 0.1, 1 };
};

// Single-line editable text box for card cells and notes. No border
// (ST_NO_RECT) and no background, so the text reads as written on the form;
// while a box has focus fnc_openRangeCard / fnc_createNoteCtrl tint it
// faintly (RC_EDIT_FOCUS_BG) so you can see where you're typing.
#define ST_NO_RECT  0x200
class RC_RscEdit {
    type = 2;               // CT_EDIT
    idc = -1;
    style = ST_LEFT + ST_NO_RECT;
    font = FONT_DEFAULT;
    sizeEx = 0.028;
    text = "";
    canModify = 1;
    autocomplete = "";
    colorText[] = { 0, 0, 0, 1 };
    colorSelection[] = { 0.3, 0.5, 1, 0.5 };
    colorDisabled[] = { 0.5, 0.5, 0.5, 1 };
    colorBackground[] = { 0, 0, 0, 0 };
    x = 0; y = 0; w = 0.1; h = 0.03;
    tooltip = "";
};

// Form cell classes, one per character limit (maxChars is only reliable when
// set in config, not via script). Created at runtime by fnc_openRangeCard
// from RC_cellDefs (XEH_preInit.sqf); ctrlCreate needs top-level classes.
// Font height is set at runtime to fit each box.
#define RC_CELL_CLASS(N) class RC_Cell_##N: RC_RscEdit { maxChars = N; }
RC_CELL_CLASS(3);
RC_CELL_CLASS(4);
RC_CELL_CLASS(5);
RC_CELL_CLASS(6);
RC_CELL_CLASS(8);
RC_CELL_CLASS(14);
RC_CELL_CLASS(28);
RC_CELL_CLASS(30);
#undef RC_CELL_CLASS

// Remarks: multi-line edit (ST_MULTI). Enter starts a new line.
class RC_Cell_Remarks: RC_RscEdit {
    style = 16 + ST_NO_RECT;    // ST_MULTI, no border
    maxChars = 200;
    lineSpacing = 1;
};

// Free text note (Text tool). Borderless and transparent like the cells;
// width is fitted to the text at runtime (fnc_fitNote) and the text colour
// is the note's pen colour.
class RC_Note: RC_RscEdit {
    maxChars = 40;          // keep equal to RC_NOTE_MAXCHARS
};

class RC_RscControlsGroupNoScrollbars {
    type = 15;
    idc = -1;
    style = 16;   // no HScroll + no VScroll
    x = 0; y = 0; w = 0.5; h = 0.5;
    class VScrollbar { width = 0; height = 0; scrollSpeed = 0; };
    class HScrollbar { width = 0; height = 0; scrollSpeed = 0; };
    class ScrollBar {
        color[] = { 1, 1, 1, 0 };
        colorActive[] = { 1, 1, 1, 0 };
        colorDisabled[] = { 1, 1, 1, 0 };
        thumb = "";
        arrowFull = "";
        arrowEmpty = "";
        border = "";
    };
    class controls {};
};
