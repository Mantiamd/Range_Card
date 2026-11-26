// Editable text cells overlaid on the range card image.
//
// Positions defined here are PLACEHOLDERS. fnc_openRangeCard.sqf repositions
// every cell at runtime using a percentage table so cells scale with the
// aspect-corrected card rect. To add a new cell:
//
//   1. Add IDC_RC_CELL_<NAME> constant in script_component.hpp.
//   2. Add a class here inheriting RC_RscEdit and set its idc + maxChars.
//   3. Add [idc, xPct, yPct, wPct, hPct] to _cells in fnc_openRangeCard.sqf.
//   4. Read percentages off the top-left cursor readout (open the dialog and
//      hover over the corners of the printed slot on the card), then paste
//      them into the _cells table and pack.
//
// maxChars caps the character count per cell so the input can't visually
// overflow the box. Tune per-cell here (ACE convention: this attribute is
// only reliable when set at class-definition time, not via ctrlSetAttribute).

class RC_Cell_SQD: RC_RscEdit {
    idc = IDC_RC_CELL_SQD;
    maxChars = 3;
    tooltip = "Squad";
};

class RC_Cell_PLT: RC_RscEdit {
    idc = IDC_RC_CELL_PLT;
    maxChars = 3;
    tooltip = "Platoon";
};

class RC_Cell_CO: RC_RscEdit {
    idc = IDC_RC_CELL_CO;
    maxChars = 3;
    tooltip = "Company";
};
