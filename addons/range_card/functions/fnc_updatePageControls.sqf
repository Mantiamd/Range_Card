#include "..\script_component.hpp"

// Refreshes the page row ("Page n / total", arrow and New Page enable
// state) without redrawing any ink. Used by fnc_renderPage and when a page
// arrives from another player while the card is open.
// Params: [display]

params ["_display"];

if (isNull _display) exitWith { false };

private _count = count RC_pages;
(_display displayCtrl IDC_RC_PAGE_LABEL) ctrlSetText format [localize "STR_RC_PageOf", RC_pageIndex + 1, _count];
(_display displayCtrl IDC_RC_PAGE_PREV) ctrlEnable (RC_pageIndex > 0);
(_display displayCtrl IDC_RC_PAGE_NEXT) ctrlEnable (RC_pageIndex < _count - 1);
(_display displayCtrl IDC_RC_PAGE_NEW)  ctrlEnable (_count < RC_MAX_PAGES);

true
