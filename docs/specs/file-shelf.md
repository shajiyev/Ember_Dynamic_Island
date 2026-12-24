# Milestone 2, feature 7 design: the file shelf (#15)

Date: 2026-11-16. Status: built 2026-11-16 and checked on screen on macOS 26.6.2. The
design changed during the checks; this spec describes what was built, and "Changed after
the checks" lists what moved from the first design.

## Goal

Drop files on the notch to keep them handy, or send them with AirDrop (the website's
promise). The shelf is a fourth panel tab that holds links to files the user parks there
while working; they can be dragged out again, opened, or sent with AirDrop.

When this is done, a user drags a PDF from Finder towards the notch: the panel opens on the
Shelf tab, with an AirDrop area on the left and the shelf on the right. Dropping on the shelf
adds the PDF; later the user drags it from the shelf into a Mail message,
and it stays on the shelf until they remove it or quit Ember.

Mocked up while designing (`.superpowers/brainstorm/`, not committed).

## What the user sees

### The Shelf tab

- A tab after Music, **Shelf**, with a tray icon (`tray.full`), in both panel layouts. The
  tab row's order is Music, Shelf, Timer, Calendar, all left of the notch.
- **Always the same view:** on the left fifth, the **AirDrop** area (a dashed frame tinted
  AirDrop blue, its symbol and "AirDrop", and in its corner a button for the Mac's AirDrop
  receiving mode; see "AirDrop receiving mode"); on the rest, the **shelf** (a white dashed frame).
- **Items** in one row inside the shelf, **newest first**: the file's thumbnail (a real
  preview for images, PDFs and videos; the Finder icon otherwise), 44 pt, with its name
  under it (one line, shortened in the middle). The row scrolls sideways when it holds more
  than fit.
- **Clear all**, small in the shelf's top-right corner while it holds items, with how many there
  are left of it (since 2026-12-24, asked by the user; `PanelCount`, shared with Clipboard).
- **Empty:** the shelf shows the tray symbol and "Drop files here to keep them handy".

### Dropping files

- Dragging one or more **files or folders** over the closed pill opens the panel at once on
  the Shelf tab. The area under the pointer lights up: a solid outline and a soft fill, blue
  for AirDrop, Ember rose for the shelf.
- This works even with "Open the panel with: Click": dragging something to the notch is
  intent enough.
- **On the shelf:** the items go to the front. A file already on the shelf is not added
  twice: it moves to the front.
- **On AirDrop:** macOS's own AirDrop window opens with the items, in front, without keeping
  them; the panel closes.
- Moving the files away from the panel without dropping closes it after the usual close
  delay, as when the pointer leaves.
- Anything that is not a file (selected text, a link, an image straight out of a browser) is
  not accepted: the pill does not open for it.
- macOS can open Mission Control when something is held against the top of the screen.
  Settings → Shelf explains it and opens System Settings → Desktop & Dock, where "Drag
  windows to top of screen to enter Mission Control" can be turned off; the README has the
  same tip.

### Working with items

- **Click** switches an item in or out of the selection, whatever else is selected: a
  second item clicked joins the first, a selected item clicked leaves it (since 2026-12-12;
  ⌘ no longer matters). Selected items show a soft highlight, a light outline and a white
  check in their top-left corner (since 2026-12-12). Clicking empty space clears the
  selection.
- **A box** (since 2026-12-12): pressing on the shelf's empty space and moving draws a
  see-through box (a light fill and a thin light border) from that point to the pointer.
  The items it touches join the selection while it is drawn, the ones selected before
  stay; shrinking it off an item lets that item go again (unless it was selected before).
  The box stays inside the shelf's area: past its edges it stops at them. With the pointer
  near the shelf's left or right edge (or past it) the row scrolls that way, faster the
  further out, and the box grows with it, as in Finder, so one box can select every file.
  The box ends when the button is let go, even outside the panel. A press without moving
  is a click.
- **Double-click** opens the file in its app; the panel closes.
- **Right-click:** Open, Show in Finder, Remove (for the clicked item, or the selection if it
  is part of it).
- **Under the pointer**, an item shows a small × in its top-right corner that removes it.
  Only one item at a time: the shelf keeps the one the pointer last entered, and drawing a
  box, dragging files out, or files added or removed clear it (since 2026-12-12: macOS
  skips some exits, and the × stayed on items the pointer had left).
  (Its top-left magnifying glass for Show in Finder was removed 2026-12-06, the user's
  choice; Show in Finder stays in the right-click menu and for VoiceOver.)
- **Dragging an item out** drags the selection if the item is in it, otherwise the item
  alone. The selection should land in the order it was made, the first item selected first
  (since 2026-12-12; a box adds items in the order it touches them). Ember hands it over
  last-selected first, because the apps it was dropped into put the files the other way
  round. Dropped files come
  onto the shelf in the order Finder hands them over. Finder decides what happens, as with any file drag: into a folder on the same disk
  it moves, onto another disk it copies, ⌥ copies; into apps (Mail, Messages, chats) it
  attaches a copy. The item stays on the shelf and follows the file if it was moved. Once
  the files are let go anywhere but back on the shelf, the panel closes.
- **Dragging items onto the AirDrop area** sends them; while the shelf's own items are
  dragged, only the AirDrop area lights up, and letting them go back on the shelf does
  nothing.
- **Clear all** empties the shelf.
- **Removing never touches the file itself;** it only takes the item off the shelf.

### What an item is

- A **link to the original file** (a macOS bookmark): nothing is copied, so it costs no disk
  space and is instant for large files.
- It **follows the file** when it is moved or renamed.
- If the file is **deleted** or its disk is ejected, the item stays, dimmed, with "Missing"
  under it; it can only be removed. It comes back to life if the disk is connected again.
- Items **stay until removed or until Ember quits** (changed 2026-11-16: at first they were
  saved across restarts). Nothing is written to disk, and nothing is sent anywhere. Turning
  the Shelf off and on again while Ember runs keeps them.

### Settings

- **Settings → Shelf**, a new page in the Productivity group (after Calendar, icon
  `tray.full`, brown as in Atoll): a **Shelf** switch, **on** by default. Footer: "Drop files
  on the notch to keep them here, or send them with AirDrop. The shelf keeps links, not
  copies."
- **Off** is fully off: no Shelf tab, and the pill accepts no drops. The saved items are
  kept, so turning it on again brings them back.
- Found by the search ("shelf", "files", "drop", "AirDrop").

### Opening on the Shelf tab (added 2026-11-16)

- **While files are dragged** over the pill, the panel shows the Shelf tab at once. If they
  are moved away without dropping, it stays on Shelf until it has closed; the next ordinary
  opening shows the usual tab.
- **After files are dropped on the shelf, or a screenshot is added,** the panel opens on
  Shelf for the next **5 seconds**, even over the tab of what the wings show (the song, the
  timer). Afterwards it opens on the tab it was on before: a drop does not change the
  remembered tab. **Settings → Shelf → Stay on the Shelf tab for:** 1–20 s, default 5.
- **Settings → General → Open the panel on:** **Last tab (Recommended)**, the default, or a
  fixed tab (Music, Shelf, Timer, Calendar).
  - **Last tab:** the panel opens on the tab of what the wings show, but when it closes it
    reopens on the same tab for the next 5 seconds, whatever the wings show (for example on
    Calendar while music plays). A drag that only passed over the panel leaves the tab from
    before it as the last tab. **Stay on the last tab for** (1–20 s, default 5) shows under
    the picker only with this choice.
  - **A fixed tab** always opens, whatever the wings show and whichever tab was last.
  - Either way, a fresh alert opens its tab once (Time's up on Timer, a calendar heads-up on
    Calendar), and a fresh drop or screenshot shows Shelf (see above). A fixed tab that is
    turned off gives way to the first tab that is on.
- **Choosing a tab** in the tab row ends every hold at once.

### Screenshots (added 2026-11-16)

- A new screenshot (macOS marks screenshots in Spotlight) goes onto the shelf by itself,
  first in the row, and the panel opens on Shelf for the next 5 seconds, so it can be dragged
  out straight away.
- **Settings → Shelf → Add screenshots to the shelf**, **on** by default; off while the shelf
  is off. Like any item, it is a link: the screenshot stays where macOS saved it.
- Screenshots are saved on the Desktop by default. **A permission is needed (corrected
  2026-11-23):** the 2026-11-16 checks ran from Xcode, and macOS then counts Xcode, which may
  see the Desktop, as responsible for Ember, so nothing seemed to be needed. Run on its own,
  Ember saw no screenshots: Spotlight leaves out a protected folder's files for an app
  without access, without asking. Ember now opens the screenshot folder (the Desktop, or
  the one chosen in the Screenshot app, `ScreenshotFolder`) once before watching, which
  brings macOS's question; onboarding's Shelf page and the switch in Settings ask for it,
  and the switch is off until onboarding has asked.
- **macOS's floating thumbnail (added 2026-11-23):** while the thumbnail that slides in
  after a screenshot shows (about 5 s), macOS has not written the file yet, so the
  screenshot reaches the shelf only when it goes. Settings → Shelf (under Add screenshots
  to the shelf) and onboarding's Shelf page have a switch, **Hide macOS screenshot thumbnail**
  (named the other way round, on = shown, until 2026-12-10), that says so and hides or
  shows it as ⇧⌘5 → Options would (`ScreenshotThumbnail`,
  `com.apple.screencapture` `show-thumbnail`, on by default). It shows macOS's setting,
  read each time it appears; nothing changes unless the user flips it.


### Changed after the checks (2026-11-16)

- The Shelf tab is second, not fourth; the tab row was fitted left of the notch.
- One view instead of two drop targets replacing the shelf during a drag: the AirDrop area
  (20%, blue) beside the shelf (80%). The AirDrop and Clear all buttons of the bottom row
  went: AirDrop is a drop area, Clear all sits in the shelf's corner.
- Shelf items can be dragged onto the AirDrop area.
- Show in Finder on hover, beside the ×; the panel closes once dragged items are let go
  anywhere but back on the shelf.
- Screenshots go onto the shelf; the panel opens on Shelf for a while after a drop or a
  screenshot, with its own time in Settings → Shelf.
- Settings → General → Open the panel on (Last tab, or a fixed tab; #39), and the last-tab
  cooldown for every tab.
- The shelf is no longer saved: it starts empty at each launch.
- Fixed: SwiftUI sends one more drag update about 0.3 s after a drop, which lit the targets
  again; the pill ignores updates outside a drag. A tap gesture around the items emptied
  the selection a ⌘-click added to; the empty space that clears it now sits behind them.

The shelf shows nothing in the wings: the panel shows it.

### Quick Look (added 2026-11-20)

As in Finder: select an item (or several with ⌘-click) and press **Space**; Quick Look
opens with the file. With several, the arrow keys move between them. **Space** or **Esc**
closes it. The right-click menu has a **Quick Look** item too. A missing file cannot be
previewed: Space and the menu item do nothing for it.

- **Why Space has to be borrowed:** the panel never takes keyboard focus (it stays out of
  the way; decisions 2026-11-11). So while the panel is open **on the Shelf tab with
  something selected**, Ember takes Space for itself (a temporary `GlobalHotKey`, as Esc for
  the keyboard shortcut); the rest of the time Space works as usual everywhere.
- Quick Look is macOS's own preview window (`QLPreviewPanel`); Ember is its controller
  (`ShelfQuickLook`) and comes to the front so the window can take the keys. The panel may
  close behind it as usual; the preview stays until closed.
- Over a full-screen app (fixed 2026-11-23): the preview window gets the pill window's
  space behaviour (it may join any space, a full-screen app's too,
  `ShelfQuickLook.spaceBehavior`). Without it, it opened on the desktop's space, out of
  sight.
- The files previewed are the selection's, in the shelf's order
  (`ShelfList.itemsForQuickLook(selection:)`), found again first, missing ones left out.

Until 2026-11-20 Quick Look previews were in "Not in this feature"; the user asked for them.

### AirDrop receiving mode (added 2026-12-09)

Who may AirDrop files to this Mac, set from the AirDrop area, as in Control Center.

```
┌ ─ ─ ─ ─ ─ ─ ┐
 (👥)                 small round button; a click opens the menu
     ((•))
    AirDrop
└ ─ ─ ─ ─ ─ ─ ┘
     Off
   ✓ Contacts Only
     Everyone for 10 Minutes
       Then back to Contacts Only, so strangers can't keep sending you files
```

- In the AirDrop area's top-left corner, 6 in, a small round button drawn like the shelf's
  Clear all (a 20 circle of white at 10%, 20% under the pointer). Its icon shows the Mac's
  current mode: two people for Contacts Only (`person.2.fill`), a globe for Everyone
  (`globe`), a crossed-out person for Off (`person.slash.fill`); its tooltip names it.
  A click opens a menu under the pointer: **Off**, **Contacts Only**, **Everyone for 10
  Minutes** (with the grey line above under it, saying why), the current one checked.
  Choosing one changes it at once; Control Center shows the same.
- **Everyone lasts 10 minutes**, as from Control Center: then Ember turns it back to
  Contacts Only, unless it was changed meanwhile. Set by Ember, macOS keeps Everyone with no
  end (checked 2026-12-09: still Everyone in Control Center after 13 minutes), so the end is
  Ember's own. If Ember quits within the 10 minutes, Everyone stays (the user's choice).
- The mode is read each time the button appears and when it is clicked, so a change made in
  Control Center shows. If macOS holds a value Ember does not know, the button shows `…`
  and the menu checks nothing.
- First built as a grey line under "AirDrop" ("Contacts Only ⌄"); changed the same day,
  the user's choice: "Contacts Only" filled the area's width.
- Checked on screen by the user on macOS 26.6.2 (2026-12-09).
- Dropping files on the area still sends them with AirDrop, as before.
- **How:** the mode is macOS's `com.apple.sharingd` `DiscoverableMode` ("Off", "Contacts
  Only", "Everyone"). macOS has no public way to set it, so Ember writes it and restarts
  macOS's sharing process (`killall sharingd`), which picks it up; Handoff and Universal
  Clipboard pause for about a second. Checked on macOS 26.6.2: all three modes showed in
  Control Center.
- Atoll's corner button on its share area picks the sharing service instead (AirDrop,
  Messages, Mail…); the user wanted the receiving mode. Level 1: only the idea of a setting
  in that area.

### Removing a file moves it to the Trash (added 2026-12-16)

The user's request: a setting so that getting rid of a file on the shelf gets rid of the
file on the Mac too, one by one or with Clear all.

- **Settings → Shelf → "Removing a file moves it to the Trash"**, a switch, **off** by
  default, in its own section after the screenshots (disabled while the Shelf is off).
  Footer: "Turned on, the × on a file, Move to Trash and Trash all take the file itself to
  the Trash as well, not only off the shelf. Quitting Ember only empties the shelf."
  Reset with the Shelf page; found by "delete", "trash", "bin", "clear all".
- **The Trash, never deleted for good** (the user's choice): as ⌘⌫ in Finder, so a
  mis-click can be undone from the Trash.
- **Turned on,** the × on an item, right-click → Remove and Clear all also move the files to
  the Trash, and say so: the menu reads **Move to Trash** (**Move 3 Items to Trash**), the
  button **Trash all**, the ×'s help "Move to the Trash", VoiceOver's action Move to Trash.
- **Never trashed:** quitting (it only empties the shelf), dragging a file out (it moves or
  copies as before), a missing file (it only leaves the shelf). A file the Trash cannot
  take stays where it is; its item leaves the shelf all the same.
- **In onboarding (asked and built 2026-12-16):** the Shelf page shows this switch under
  the screenshot thumbnail's, so new users learn the shelf can do it
  (docs/specs/onboarding.md).

## How it is built

### Why these approaches

- **Drops:** the pill's own window accepts file drags through SwiftUI's drop support, only
  over the pill's shape. Considered: watching every drag on the Mac (a global event monitor
  and the drag pasteboard) to open the panel before the pointer reaches the notch, as Boring
  Notch does. **Why not:** more code and a global monitor, for a small gain.
- **Dragging out:** a small AppKit drag source. **Why:** SwiftUI's own dragging carries one
  item at a time and does not let Finder move the file.
- **Nothing saved:** the shelf is for the work at hand, so it starts empty at each launch.
  Items are still bookmarks, so they follow moved files while Ember runs.

### Key files

New folder `Ember/Shelf/`:

| File | Job |
|---|---|
| `ShelfItems.swift` | The pure rules: the item list (`ShelfItem`: an id, its bookmark and last path), adding (newest first, a file already there moves to the front), removing, clearing; the selection after a click, and after a box (`ShelfBox`: the box between two points kept inside the shelf's area, the items it touches); which items a drag takes (the selection if the dragged item is in it, otherwise the item alone); `ShelfDropTarget`, the area at a drop position (AirDrop left of 0.24, the shelf right of it). |
| `ShelfBookmarks.swift` | Turning dropped files into bookmarks and bookmarks back into file URLs (following moved files, noticing missing ones); moving a removed item's file to the Trash. The only file-system code. |
| `ShelfModel.swift` | The shelf's state while Ember runs: items, selection, where each file is now, thumbnails; add, remove and clear (each optionally trashing the files, through an injected `trash` so tests never reach the real Trash), open, show in Finder, AirDrop. |
| `ShelfThumbnails.swift` | Thumbnails from Quick Look's thumbnail service, falling back to the Finder icon. |
| `ShelfPanelView.swift` | The Shelf tab: the AirDrop area, the shelf with its item row or empty line, Clear all, the hover buttons, the selection box drawn from the row's empty space. |
| `ShelfDropFrame.swift` | The dashed frame of each area, lit while files are over it; `ShelfLook`. |
| `ShelfRowScroller.swift` | Scrolls the row while a box is drawn against its edge, through the `NSScrollView` under SwiftUI's `ScrollView` (no scrolling by points in SwiftUI before macOS 15). Added 2026-12-12. |
| `ShelfItemInteraction.swift` | An item's AppKit side: click, double-click, hover, the right-click menu, and the drag source for dragging items out. |
| `ScreenshotWatcher.swift` | Notices new screenshots through Spotlight (`kMDItemIsScreenCapture`). |
| `AirDropMode.swift` | The Mac's AirDrop receiving mode (`AirDropMode`): reading it, setting it (the value, then restarting `sharingd`), Everyone's 10 minutes, the menu's words. Added 2026-12-09. |
| `AirDropModeButton.swift` | The mode button in the AirDrop area's corner and its menu. Added 2026-12-09. |

Changed:
- `Ember/Pill/PillState.swift`, `PillController.swift`, `PillView.swift`: a file drag over
  the pill opens it at once (whatever the hover setting) and holds it open while the drag
  lasts; leaving starts the close delay. While a drag is over the open panel, the pill tells
  its content where (`fileDragPosition`, 0…1 across its width), so the content can show the
  area under the files; dropped files go to the app (`onFileDrop`, with that position). It accepts
  drags only while `acceptsFileDrags` is on. The pill never refers to the shelf.
- `Ember/Panel/PanelTabs.swift`: the `shelf` tab; `PanelSelection`'s holds (Shelf during a
  drag and after a drop or screenshot, the last tab after closing), the default tab and the
  alert tab.
- `Ember/Panel/PanelView.swift`: the Shelf tab.
- `Ember/Settings/AppSettings.swift`, `SettingsPage.swift`, `SettingsSearch.swift`,
  `SettingsRow.swift`, `GeneralPage.swift`, `FeaturePages.swift`: the Shelf page (switch,
  screenshots, Shelf time, the Mission Control tip) and General's opening tab and last-tab
  time.
- `Ember/AppDelegate+Shelf.swift` (new): dropped files and screenshots to the shelf or
  AirDrop. `AppDelegate+Settings.swift`, `EmberApp.swift`: create the shelf and the
  screenshot watcher, connect a drag to the Shelf tab, apply the settings, and pass alerts
  as the panel's alert tab.

## Gotchas

- The shelf keeps bookmarks, never copies: a file that is deleted, or on a disk that is not
  connected, is missing from the shelf's point of view.
- Screenshots: the Desktop is protected, and Spotlight leaves its files out without asking
  anything. Ember must open the folder once first (`ScreenshotFolder.requestAccess()`). Run
  from Xcode it works without, because macOS counts Xcode's access: test a packaged copy.
- With macOS's floating thumbnail on, a screenshot reaches the shelf only when the thumbnail
  goes: macOS writes the file then.
- The panel never has the keyboard, so Space (Quick Look) is a hot key held only while the
  Shelf tab shows a selection. Held any longer, it would take Space from every other app.
- Quick Look's window needs `canJoinAllSpaces` and `fullScreenAuxiliary`, or it opens on the
  desktop behind a full-screen app.
- macOS skips some pointer exits, so the shelf keeps the one item that shows ×, not each item.
- A drag's end must arrive even after the tab has gone, and a box let go outside the panel
  gets no release: `followBox()` looks at the mouse button itself.
- A dragged selection is handed over last-selected first, so the files land as selected.
- AirDrop's receiving mode is not a public API (`DiscoverableMode`, then restarting
  `sharingd`). Set this way, Everyone never ends by itself: Ember ends it after 10 minutes,
  but not if it has quit by then.
- macOS can open Mission Control when a file is held at the top of the screen (README, Tips).

## Tests

Unit tests, written first:
- `ShelfItemsTests`: adding puts items first, in the dropped order; a file already there moves
  to the front without a duplicate; removing one or several; clearing; a click switching an
  item in or out of the selection (since 2026-12-12); the box kept inside the shelf's area,
  and the items it touches joining what was selected before; dragging an unselected item takes it alone, a selected one takes the
  selection; which area a drop position falls in, and that the shelf's own items only go
  to AirDrop.
- `AirDropModeTests` (added 2026-12-09): each stored value gives its mode and back; an
  unknown or missing value gives none; Everyone's menu words and 10 minutes; only Everyone
  turns back to Contacts Only when the time is up.
- `ShelfModelTests` (added 2026-12-16): removing only takes items off the shelf unless
  trashing is chosen; removing and clearing with trashing send the files that are there to
  the Trash (a stand-in), skipping a missing one.
- `ShelfBookmarksTests`: a dropped file is found again; a moved file is followed; a deleted
  file is missing.
- `PillModelTests`, `PillControllerTests`: a file drag opens the pill even with hover off;
  leaving starts the close delay; the panel stays open while the drag is over it; a late
  drag update after a drop does not light the targets again.
- `PanelTabsTests`: the Shelf holds, the last-tab hold, a fixed default tab, alerts.
- `AppSettingsTests`, `SettingsSearchTests`: the switches and times (defaults, limits,
  saving), the opening tab, and their search words.

Checked on screen by the user on macOS 26.6.2 (all passed): the tab and its look in both
layouts; dropping on the shelf and on AirDrop, with hover on and off; non-files refused;
selecting, ⌘-click, double-click, the right-click menu, Show in Finder, ×, Clear all;
dragging out to Finder (move, ⌥ copy), Mail and AirDrop, and back onto the shelf; renamed,
moved and deleted files; screenshots on and off; the opening tab and both cooldowns; quit
and reopen (empty); no Files & Folders prompt; the Desktop & Dock button; the Shelf switch;
Music, Timer, Calendar and the volume strip unchanged.

## Risks to check early

- **Drops on the pill's window:** a non-activating, transparent panel above the menu bar must
  receive drag events over the pill's shape and not swallow them elsewhere.
- **Finder moving a file dragged out:** the drag source must offer move as well as copy, and
  Finder must honour it.
- **AirDrop from a menu bar app:** the sharing service must show its window in front.
- **Files & Folders permission:** reading a shelved file in Desktop, Documents or Downloads
  (its thumbnail, for example) might make macOS ask for access. Checked: no prompt appeared
  (macOS 26.6.2), so no prompt text or README line is needed.

- **AirDrop receiving mode (2026-12-09):** writing `DiscoverableMode` and restarting
  `sharingd` is not a public API and could stop working in a later macOS; checked on
  macOS 26.6.2. On macOS 15.6.1 (the UTM VM, 2026-12-09) the value is written and read back
  and `sharingd` restarts, but the VM has no Wi-Fi or Bluetooth, so AirDrop itself cannot
  run there and its effect is unchecked; it needs a real Mac on macOS 15.

## Code reused from Atoll / Boring Notch

Level 1 (see CLAUDE.md): both have a shelf; the ideas (an AirDrop drop area beside the
shelf, bookmarks, Quick Look thumbnails) are written our own way. If a snippet is adapted during building, it is
noted here.

## Not in this feature

Text, links and browser images on the shelf; copies of files; a count
in the wings; sharing other than AirDrop; dragging a file onto the pill to open the panel
before the pointer reaches the notch.
