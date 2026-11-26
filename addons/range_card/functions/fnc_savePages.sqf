#include "..\script_component.hpp"

// Writes RC_pages / RC_pageIndex / RC_penIndex to profileNamespace and
// flushes it to disk. Called on dialog close, page switch, new page and
// delete page (not per stroke: saveProfileNamespace writes the whole file).
// A deep copy is stored so later in-memory edits don't alias the profile.

if (isNil "RC_pages") exitWith { false };

profileNamespace setVariable [RC_SAVE_KEY, [
    RC_SAVE_VERSION,
    +RC_pages,
    RC_pageIndex,
    missionNamespace getVariable ["RC_penIndex", 0]
]];
saveProfileNamespace;

true
