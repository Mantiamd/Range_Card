// Function list. One entry per SQF file in functions\. XEH_preInit.sqf reads
// this list to compile each into a RC_fnc_<name> global. Kept out of the
// preInit file so adding a new function is a one-line change here.

// Dialog
PREP(openRangeCard);
PREP(setPen);
PREP(setTool);
PREP(undo);
PREP(clear);
PREP(confirmClick);

// Drawing
PREP(onDrawStart);
PREP(onDrawMove);
PREP(onDrawEnd);
PREP(finishStroke);
PREP(drawSegment);
PREP(drawStroke);
PREP(erasePolyline);
PREP(eraseAt);
PREP(updateEraserCursor);
PREP(pushHistory);

// Text notes
PREP(addNote);
PREP(createNoteCtrl);
PREP(deleteNote);
PREP(fitNote);

// Pages and saving
PREP(createPage);
PREP(sanitizePage);
PREP(loadPages);
PREP(savePages);
PREP(storeCells);
PREP(renderPage);
PREP(changePage);
PREP(newPage);
PREP(deletePage);
PREP(updatePageControls);
PREP(pageLabel);

// Handover / copy
PREP(hasCard);
PREP(sendPage);
PREP(onReceivePage);
PREP(onPageResult);
