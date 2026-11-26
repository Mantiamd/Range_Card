#include "script_component.hpp"

class CfgPatches {
    class RC_range_card {
        name = "Range Card";
        author = "manti";
        url = "";
        // Only depends on things we actually call: ACE3 self-interaction menu and CBA XEH.
        requiredAddons[] = { "ace_interact_menu", "cba_xeh" };
        requiredVersion = 2.10;
        units[] = {};
        weapons[] = { "RC_RangeCard" };
    };
};

// CBA Extended Event Handlers: anonymous logic class is the standard CBA pattern so we
// don't attach preInit/postInit to a specific unit class.
class Extended_PreInit_EventHandlers {
    class RC_range_card {
        init = "call compile preprocessFileLineNumbers '\range_card\XEH_preInit.sqf'";
    };
};

class Extended_PostInit_EventHandlers {
    class RC_range_card {
        // clientInit only: nothing in Phase 1 runs server-side.
        clientInit = "call compile preprocessFileLineNumbers '\range_card\XEH_postInit.sqf'";
    };
};

class CfgWeapons {
    // Forward-declare parents we inherit from so the config compiler can resolve them.
    class ACE_ItemCore;
    class CBA_MiscItem_ItemInfo;

    class RC_RangeCard: ACE_ItemCore {
        scope = 2;
        author = "manti";
        displayName = "$STR_RC_RangeCard_Name";
        descriptionShort = "$STR_RC_RangeCard_Desc";
        picture = "\range_card\data\icon_ca.paa";
        // ItemInfo makes it a real inventory item that lives in a uniform/vest slot.
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 1;
        };
    };
};

#include "ui\defines.hpp"
#include "ui\RscRangeCard.hpp"
