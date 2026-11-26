#include "..\script_component.hpp"

// Returns a new blank page: [id, cells, strokes]. See script_component.hpp
// for the page format. The id only needs to be unique per player's set of
// pages (and unlikely to clash with a page received from someone else).

private _id = format ["%1-%2-%3",
    floor random 1e6,
    floor ((diag_tickTime * 1000) mod 1e6),
    floor random 1e6
];

[_id, RC_CELL_IDCS apply { "" }, [], []]
