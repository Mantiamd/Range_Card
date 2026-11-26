// Component-wide macros for the Range Card addon.
// Kept intentionally small: Phase 1 does not need CBA's full script_macros_common,
// so we only define what the SQF files actually reference.

#define PREFIX          rc
#define COMPONENT       range_card
#define COMPONENT_STR   "range_card"

// NOTE ON VIRTUAL PATHS
// Runtime paths in this addon (XEH init strings, ctrlCreate assets, item
// picture, etc.) are hardcoded to "\range_card\...". $PBOPREFIX$ is set to
// "range_card" so the packed PBO resolves the same paths. If the prefix is
// ever changed, every "\range_card\" path must change with it.

// Dialog / control IDCs. Centralised so the .hpp and .sqf agree on numbers.
// Mouse events are attached at the display level (displayAddEventHandler in
// fnc_openRangeCard.sqf), so there is no dedicated "capture" control on top
// of the canvas: display-level handlers fire reliably even when segments,
// buttons, or edits are stacked above the canvas.
#define IDD_RC_DIALOG   8801
#define IDC_RC_BG       8810
#define IDC_RC_CANVAS   8811

// Toolbar buttons.
#define IDC_RC_UNDO     8820
#define IDC_RC_CLEAR    8821
#define IDC_RC_CLOSE    8822

// Editable card cells (RscEdit). Reserved IDC range: 8830-8839. Add one
// constant per printed cell; the class in RscRangeCard_cells.hpp and the
// row in fnc_openRangeCard.sqf's _cells table use the same name. Cell IDs
// mirror the labels printed on the card art (SQD/PLT/CO in the top-left
// block of the Standard Range Card, DA Form 5517).
#define IDC_RC_CELL_SQD     8830
#define IDC_RC_CELL_PLT     8831
#define IDC_RC_CELL_CO      8832

// Page cell order. Index i in this list is index i in a page's cell array,
// so never reorder it (saved pages would show text in the wrong boxes);
// only append.
// The full list of form cells (SQD/PLT/CO, data section, table, remarks)
// is RC_cellDefs, built in XEH_preInit.sqf: one row per cell
// [idc, class, xPct, yPct, wPct, hPct, maxChars]. Row i = page cell i.
#define RC_CELL_IDCS        (RC_cellDefs apply { _x select 0 })
#define RC_CELL_MAXCHARS(i) ((RC_cellDefs select (i)) select 6)

// Page controls (row centred below the card).
#define IDC_RC_PAGE_PREV    8860
#define IDC_RC_PAGE_LABEL   8861
#define IDC_RC_PAGE_NEXT    8862
#define IDC_RC_PAGE_NEW     8863
#define IDC_RC_PAGE_DELETE  8864

// ---------------------------------------------------------------------------
// Pages and saving
//
// Data lives in two client-local globals, loaded from the profile at
// postInit (fnc_loadPages) and written back by fnc_savePages:
//   RC_pages      array of pages
//   RC_pageIndex  page currently shown
// One page = [id, cells, strokes, notes]
//   id       string, unique per page (used later to hand pages over)
//   cells    array of strings, one per RC_CELL_IDCS entry
//   strokes  array of [penIndex, [x1, y1, x2, y2, ...]]
//   notes    array of [x, y, text, penIndex] (Text tool). Added later than
//            the rest: pages saved without it are read as having no notes.
// Points are CARD FRACTIONS (0..1 of the card texture rect), never UI
// units, so a page renders identically on any resolution / UI scale.
// The profile holds [RC_SAVE_VERSION, pages, pageIndex, penIndex].
// Bump RC_SAVE_VERSION if the page format changes incompatibly.
// ---------------------------------------------------------------------------
#define RC_SAVE_KEY         "RC_rangeCard_save"
#define RC_SAVE_VERSION     1
#define RC_MAX_PAGES        5
// Caps bound the save file and the future handover payload. Lowering them
// later truncates existing saved pages (fnc_sanitizePage), so raise only.
#define RC_MAX_STROKES      500     // strokes per page
#define RC_MAX_POINTS       2000    // numbers per stroke (= 1000 x/y points)
#define RC_MIN_STEP         0.003   // card fraction (~3-4 px at 1080p+); shorter moves are dropped
#define RC_ROUND4(v)        ((round ((v) * 10000)) / 10000)

// ---------------------------------------------------------------------------
// Handover / copy (player to player, via CBA targeted events)
//   sender   --RC_EVT_RECEIVE [page, senderName, senderUnit, transferId, isMove]-->  receiver
//   receiver --RC_EVT_RESULT  [transferId, ok, reason, receiverName]-->              sender
// The receiver sanitises the page and appends it; the sender deletes its
// own copy of a handed-over page ONLY after an ok result, so a failed or
// lost transfer never loses the page. Pending transfers time out after
// RC_TRANSFER_TIMEOUT seconds.
// ---------------------------------------------------------------------------
#define RC_ITEM_LOWER           "rc_rangecard"
#define RC_EVT_RECEIVE          "RC_receivePage"
#define RC_EVT_RESULT           "RC_pageResult"
#define RC_TRANSFER_TIMEOUT     15

// Debug cursor readout. A small always-on label that prints the current
// mouse position as card-fraction coordinates. Copy the numbers into the
// _cells table in fnc_openRangeCard.sqf to place a new cell.
#define IDC_RC_CURSOR_READOUT   8840

// Pen colour swatches (buttons) and the frames drawn behind them. The frame
// of the selected pen turns white; that is the selection indicator.
#define IDC_RC_PEN_BLACK        8823
#define IDC_RC_PEN_GREY         8824
#define IDC_RC_PEN_RED          8825
#define IDC_RC_PEN_FRAME_BLACK  8850
#define IDC_RC_PEN_FRAME_GREY   8851
#define IDC_RC_PEN_FRAME_RED    8852

// Tool buttons (Pen / Line / Erase / Text) and their frames; selected frame
// turns white. Tool index: 0 = freehand pen (default), 1 = straight line,
// 2 = eraser, 3 = text note. Keep both lists in this order.
#define IDC_RC_TOOL_PEN         8826
#define IDC_RC_TOOL_LINE        8827
#define IDC_RC_TOOL_ERASE       8828
#define IDC_RC_TOOL_TEXT        8829
#define IDC_RC_TOOL_FRAME_PEN   8853
#define IDC_RC_TOOL_FRAME_LINE  8854
#define IDC_RC_TOOL_FRAME_ERASE 8855
#define IDC_RC_TOOL_FRAME_TEXT  8856
#define RC_TOOL_BUTTONS         [IDC_RC_TOOL_PEN, IDC_RC_TOOL_LINE, IDC_RC_TOOL_ERASE, IDC_RC_TOOL_TEXT]
#define RC_TOOL_FRAMES          [IDC_RC_TOOL_FRAME_PEN, IDC_RC_TOOL_FRAME_LINE, IDC_RC_TOOL_FRAME_ERASE, IDC_RC_TOOL_FRAME_TEXT]

// Free text notes (Text tool): one line each, placed anywhere on the paper.
// Page data: notes = array of [x, y, text, penIndex], x/y = top-left of the
// box in card fractions. Size is fixed in card fractions so notes look the
// same on every screen. An empty note is removed when it loses focus.
// Width follows the text (fnc_fitNote): RC_NOTE_MINW when empty, never
// past the paper's right edge. x is clamped so at least RC_NOTE_MINW fits.
#define RC_MAX_NOTES            40
#define RC_NOTE_MAXCHARS        40
#define RC_NOTE_MINW            0.03
#define RC_NOTE_H               0.024

// Faint tint on a text box (cell or note) while it has keyboard focus.
#define RC_EDIT_FOCUS_BG        [1, 1, 0.6, 0.35]
#define RC_EDIT_IDLE_BG         [0, 0, 0, 0]

// Eraser: rubs out ink within this radius (card fraction, ~4x pen width)
// of the cursor path, splitting strokes into the pieces left over. The
// outline square that follows the cursor in Erase mode is IDC_RC_ERASER_CURSOR.
#define RC_ERASER_RADIUS        0.006
#define IDC_RC_ERASER_CURSOR    8841

// Undo history (per display, current page only, this session): entries are
// ["stroke"] or ["erase", strokesBeforeTheErase]. Capped; with no history
// (e.g. right after opening) Undo falls back to removing the last stroke.
#define RC_HISTORY_MAX          50
#define RC_LINE_SNAP_DEG        15      // Shift-snap step for the line tool

// Pen appearance. Colours are bare RGBA lists so the same define works in
// config ({RC_PEN_BLACK}) and in SQF ([RC_PEN_BLACK]). Pen index order:
// 0 = black (default), 1 = grey, 2 = red. Keep RC_PEN_COLORS, the swatch
// IDCs and the frame IDCs in this same order.
#define RC_PEN_THICKNESS    0.0025
#define RC_PEN_BLACK        0.05, 0.05, 0.05, 1
#define RC_PEN_GREY         0.50, 0.50, 0.50, 1
#define RC_PEN_RED          0.80, 0.08, 0.08, 1
#define RC_PEN_COLORS       [[RC_PEN_BLACK], [RC_PEN_GREY], [RC_PEN_RED]]
#define RC_PEN_SWATCHES     [IDC_RC_PEN_BLACK, IDC_RC_PEN_GREY, IDC_RC_PEN_RED]
#define RC_PEN_FRAMES       [IDC_RC_PEN_FRAME_BLACK, IDC_RC_PEN_FRAME_GREY, IDC_RC_PEN_FRAME_RED]

// Horizontal extent of the paper inside range_card_bg.paa, as a fraction of
// the texture width (measured from the texture's alpha channel: opaque
// pixels 56..456 of 512). The rest is transparent margin; drawing is limited
// to this band. Vertically the paper fills the whole texture.
#define RC_PAPER_X0         0.109
#define RC_PAPER_X1         0.893
