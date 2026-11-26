#include "..\script_component.hpp"

// True if the unit carries a range card anywhere in uniform/vest/backpack.
// Case-insensitive: some inventory commands lower-case classnames.
// Params: [unit]

params [["_unit", objNull, [objNull]]];

(items _unit) findIf { (toLower _x) == RC_ITEM_LOWER } != -1
