#include "script_component.hpp"

// Compile every function listed in XEH_PREP.hpp into a global RC_fnc_<name>.
// Local #define keeps the macro scoped to this file so it can't leak.
#define PREP(fncName) RC_fnc_##fncName = compile preprocessFileLineNumbers '\range_card\functions\fnc_##fncName##.sqf'

#include "XEH_PREP.hpp"

#undef PREP

// ---------------------------------------------------------------------------
// Form cells (text boxes printed on the card).
// One row per cell: [idc, class, xPct, yPct, wPct, hPct, maxChars]
//   - positions are fractions of the card texture (0..1), measured from the
//     printed lines in range_card_bg.paa (px / 512)
//   - class = config class (top level, defines.hpp) carrying maxChars; the
//     SQD/PLT/CO cells are declared in the dialog, the rest are created at
//     open time by fnc_openRangeCard
//   - ROW ORDER = INDEX IN A PAGE'S CELL ARRAY. Never reorder or remove rows
//     (saved/handed-over pages would put text in the wrong boxes); only append.
// ---------------------------------------------------------------------------
RC_cellDefs = [
    // Header block (measured with the cursor readout)
    [IDC_RC_CELL_SQD, "RC_Cell_SQD", 0.166, 0.064, 0.054, 0.020, 3],
    [IDC_RC_CELL_PLT, "RC_Cell_PLT", 0.163, 0.092, 0.054, 0.020, 3],
    [IDC_RC_CELL_CO,  "RC_Cell_CO",  0.163, 0.116, 0.054, 0.020, 3],

    // Data section
    [8900, "RC_Cell_30", 0.1211, 0.6289, 0.4355, 0.0195, 30],   // Position identification
    [8901, "RC_Cell_14", 0.5645, 0.6289, 0.3145, 0.0195, 14],   // Date
    [8902, "RC_Cell_28", 0.1211, 0.6641, 0.3965, 0.0195, 28],   // Weapon
    [8903, "RC_Cell_6",  0.6973, 0.6543, 0.1758, 0.0176, 6],    // Each circle equals ___ meters

    // Table: 6 rows x [No, Direction/Deflection, Elevation, Range, Ammo, Description]
    [8904, "RC_Cell_3",  0.1211, 0.7207, 0.0898, 0.0312, 3],
    [8905, "RC_Cell_8",  0.2148, 0.7207, 0.1523, 0.0312, 8],
    [8906, "RC_Cell_8",  0.3711, 0.7207, 0.1484, 0.0312, 8],
    [8907, "RC_Cell_5",  0.5234, 0.7207, 0.0840, 0.0312, 5],
    [8908, "RC_Cell_4",  0.6113, 0.7207, 0.0625, 0.0312, 4],
    [8909, "RC_Cell_28", 0.6777, 0.7207, 0.2012, 0.0312, 28],
    [8910, "RC_Cell_3",  0.1211, 0.7559, 0.0898, 0.0254, 3],
    [8911, "RC_Cell_8",  0.2148, 0.7559, 0.1523, 0.0254, 8],
    [8912, "RC_Cell_8",  0.3711, 0.7559, 0.1484, 0.0254, 8],
    [8913, "RC_Cell_5",  0.5234, 0.7559, 0.0840, 0.0254, 5],
    [8914, "RC_Cell_4",  0.6113, 0.7559, 0.0625, 0.0254, 4],
    [8915, "RC_Cell_28", 0.6777, 0.7559, 0.2012, 0.0254, 28],
    [8916, "RC_Cell_3",  0.1211, 0.7852, 0.0898, 0.0254, 3],
    [8917, "RC_Cell_8",  0.2148, 0.7852, 0.1523, 0.0254, 8],
    [8918, "RC_Cell_8",  0.3711, 0.7852, 0.1484, 0.0254, 8],
    [8919, "RC_Cell_5",  0.5234, 0.7852, 0.0840, 0.0254, 5],
    [8920, "RC_Cell_4",  0.6113, 0.7852, 0.0625, 0.0254, 4],
    [8921, "RC_Cell_28", 0.6777, 0.7852, 0.2012, 0.0254, 28],
    [8922, "RC_Cell_3",  0.1211, 0.8145, 0.0898, 0.0273, 3],
    [8923, "RC_Cell_8",  0.2148, 0.8145, 0.1523, 0.0273, 8],
    [8924, "RC_Cell_8",  0.3711, 0.8145, 0.1484, 0.0273, 8],
    [8925, "RC_Cell_5",  0.5234, 0.8145, 0.0840, 0.0273, 5],
    [8926, "RC_Cell_4",  0.6113, 0.8145, 0.0625, 0.0273, 4],
    [8927, "RC_Cell_28", 0.6777, 0.8145, 0.2012, 0.0273, 28],
    [8928, "RC_Cell_3",  0.1211, 0.8457, 0.0898, 0.0254, 3],
    [8929, "RC_Cell_8",  0.2148, 0.8457, 0.1523, 0.0254, 8],
    [8930, "RC_Cell_8",  0.3711, 0.8457, 0.1484, 0.0254, 8],
    [8931, "RC_Cell_5",  0.5234, 0.8457, 0.0840, 0.0254, 5],
    [8932, "RC_Cell_4",  0.6113, 0.8457, 0.0625, 0.0254, 4],
    [8933, "RC_Cell_28", 0.6777, 0.8457, 0.2012, 0.0254, 28],
    [8934, "RC_Cell_3",  0.1211, 0.8750, 0.0898, 0.0312, 3],
    [8935, "RC_Cell_8",  0.2148, 0.8750, 0.1523, 0.0312, 8],
    [8936, "RC_Cell_8",  0.3711, 0.8750, 0.1484, 0.0312, 8],
    [8937, "RC_Cell_5",  0.5234, 0.8750, 0.0840, 0.0312, 5],
    [8938, "RC_Cell_4",  0.6113, 0.8750, 0.0625, 0.0312, 4],
    [8939, "RC_Cell_28", 0.6777, 0.8750, 0.2012, 0.0312, 28],

    // Remarks (multi-line)
    [8940, "RC_Cell_Remarks", 0.1211, 0.9238, 0.7578, 0.0430, 200]
];
