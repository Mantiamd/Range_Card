# Range Card

A paper range card for Arma 3. Players carry a **Standard Range Card (DA Form 5517)** as an inventory item, open it from the ACE self-interaction menu, and fill it in the way a gunner would in the field. They can sketch sectors of fire and dead space freehand, rule straight lines for sector limits, write in the data section and target table, and add notes anywhere on the card. Cards are saved to the player's profile and survive restarts. Players can also hand a page to another player or give them a copy.

**Author:** GoonSix · [Support on Patreon](https://www.patreon.com/GoonSix)

---

## Features

**Drawing**
- **Pen:** freehand drawing with the mouse.
- **Line:** press, drag and release for a straight line, with a live preview. Hold **Shift** to snap to 15° steps (horizontal, vertical, 45° and so on).
- **Erase:** rubs out only the ink under the eraser. Lines are split cleanly, so you can trim a sector line or cut a gap in it. An outline shows the eraser's size.
- **Three pen colours:** black (default), grey and red. Each stroke keeps the colour it was drawn with.
- **Undo** steps back through drawing, lines and erasing. **Clear** wipes the page's ink and notes and needs a second click to confirm.
- Ink stays on the paper. Strokes dragged past the edge follow the edge.

**Writing**
- **Every printed field can be typed in:**
  - SQD / PLT / CO;
  - Position Identification, Date, Weapon and "Each circle equals ___ meters";
  - all 6 rows × 6 columns of the target table (No., Direction/Deflection, Elevation, Range, Ammo, Description);
  - two-line Remarks.
- **Text tool:** click anywhere on the card to place a note in the current pen colour. The note fits its text, has no box around it, and can be erased like ink.
- Typed text has no border and no background, so it reads as if written on the form.

**Pages**
- Up to **5 pages** per player, so a new card doesn't overwrite an old one.
- New Page, Delete Page (with a two-click confirm), and previous / next.

**Saving**
- Pages, typed text, notes, pen colour and the page you were on are saved to your **Arma profile**.
- They carry over between missions, servers and game restarts.

**Sharing**
- Through ACE interaction on another player:
  - **Give Copy:** you keep the page.
  - **Hand Over:** the page moves to them.
- With Hand Over, your page is deleted only after the other player's game confirms it received the page. If the transfer fails (their card is full, they have no card, or no reply), you keep your page and both players are told.

**Multiplayer**
- Works on dedicated servers. All drawing and saving happens on each player's own machine.

---

## Requirements

| Mod | Required |
|-----|----------|
| [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997) | Yes |
| [ACE3](https://steamcommunity.com/sharedfiles/filedetails/?id=463939057) | Yes (interaction menu) |

---

## Installation

1. Subscribe on the Steam Workshop, or download a release and put the `@Range_Card` folder somewhere Arma can load it.
2. Load it with CBA_A3 and ACE3.
3. **Servers:** copy `keys/Range_Card.bikey` into the server's `keys` folder if signatures are verified.

---

## How to use

### Getting a range card
The item is **Range Card** (`RC_RangeCard`), a light misc item that fits in a uniform, vest or backpack.
- **Arsenal:** find it with the misc items in the Virtual Arsenal or ACE Arsenal.
- **Eden:** add it to a unit's loadout or a crate's inventory.
- **Script:** `player addItem "RC_RangeCard";`

### Opening the card
**ACE Self-Interaction → Open Range Card.** The entry only appears while you're carrying a range card.

### The toolbar
Above the card, left to right:

| Control | What it does |
|---|---|
| **Colour swatches** (black, grey, red) | Pen colour for new strokes, lines and notes. The selected colour has a white frame. |
| **Pen** | Freehand drawing. |
| **Line** | Press at the start, drag, release at the end. Hold **Shift** to snap to 15°. |
| **Erase** | Drag over ink or notes to rub them out. |
| **Text** | Click anywhere on the card to place a note, then type. |
| **Undo** | Undoes the last stroke, line or eraser drag on this page. |
| **Clear** | Wipes all ink and notes on this page, but keeps typed form fields. Click twice to confirm. |
| **Close** | Closes the card and saves. **Esc** works too. |

Below the card: **< Page n / total >**, **New Page** and **Delete Page** (click twice to confirm).

### Filling in the form
Click any printed field and type. Clicking a field always types and never draws, so the table area is text-only. The field you're typing in is faintly highlighted.

### Text notes
- **Place:** choose **Text**, click where the note should go, and type. It uses the current pen colour.
- **Edit:** click an existing note.
- **Remove:** delete all its text and click away, or rub it out with **Erase**. **Undo** brings back an erased note.

### Sharing a page
Face another player who also carries a range card and open ACE interaction (**Interact → Range Card**):
- **Give Copy → Page n:** they get a copy and you keep yours.
- **Hand Over → Page n:** the page moves to them.

The page arrives as a new page on their card, even if their card is open. Pages are listed by number plus SQD / PLT / CO when those are filled in.

### Saving
There's nothing to do: the card saves when you close it, switch pages, add a page or delete one. Saves live in your Arma profile, so they follow you between missions and servers. They belong to you, not to the item: a dropped card doesn't carry your drawings, so use **Hand Over** to pass a page on.

---

## Limits

| | Limit |
|---|---|
| Pages per player | 5 |
| Strokes per page | 500 |
| Text notes per page | 40 (up to 40 characters each) |
| Remarks | 200 characters |

Field lengths match the printed boxes, for example 3 characters for No. and 28 for Description.

---

## Building from source

Requires **Arma 3 Tools** (Steam).

```powershell
.\build.ps1             # signed build into ..\Finished\Range_Card
.\build.ps1 -Unsigned   # quick local test build
.\build.ps1 -OutDir "D:\Arma\@Range_Card"
```

- The addon source is in `addons/range_card` and its PBO prefix is `range_card`.
- Signed builds read the private key from `..\My bikeys\Range_Card.biprivatekey`. Private keys are never committed to this repo.
