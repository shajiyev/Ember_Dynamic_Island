# Clipboard history (#16)

Designed with the user 2026-12-24, for 1.2. Status: built 2026-12-24
(docs/plans/clipboard-history.md, Tasks 1 to 4c), checked by the user on macOS 26,
and in the macOS 14 and 15 VMs (2026-12-25).

## Goal

What you copied lately, one click away. Copying something new replaces the old copy on every
Mac; Ember keeps the last ones in a tab, so a text copied ten minutes ago can be found, copied
again and pasted. It works the same on every macOS Ember supports (14 and later), whether or
not that macOS has a clipboard history of its own.

When this is done, a user turns Clipboard on, copies a few texts in any app, opens the panel
on the Clipboard tab, sees them newest first, searches for one, clicks it and pastes it with
⌘V.

## What the user sees

### The tab

```
┌──────────────────────────────────────────────────────┐
│  ♪  ⬚  ⏱  📅  ☕       ▓▓▓ notch ▓▓▓   📋  [73]  ⚙  │
│  ( 🔍 Search                    )   12   Clear all   │
│  ╭────────────────────────────────────────────────╮  │
│  │ ≡   Meeting moved to 3 pm in room 204      ✓   │  │
│  ╰────────────────────────────────────────────────╯  │
│  ╭────────────────────────────────────────────────╮  │
│  │ ≡   https://www.getember.online            ×   │  │
│  ╰────────────────────────────────────────────────╯  │
│  ╭────────────────────────────────────────────────╮  │
│  │ ≡   Thanks, I'll send it over tonight          │  │
└──────────────────────────────────────────────────────┘
```

- **Rows** across the tab, newest first: a faint rounded strip, a small text symbol, and the
  text on one line, cut with "…". Line breaks and spaces at the start are left out of the row,
  never out of the copy. About three rows and a half show; the cut one says there is more, and
  the list scrolls.
- **Under the pointer** a row is a little brighter and shows a small × that removes it.
- **A click** copies the text again and shows ✓ on the row for a moment. The panel stays open
  until the pointer leaves, as always. The row moves to the top the next time the panel opens,
  so nothing jumps under the pointer.
- **The count,** between the search and Clear all, is how many texts are kept; a search does not
  change it, as Clear all empties them all (asked by the user, 2026-12-24).
- **Clear all** empties the list. × and Clear all change only Ember's list, not what ⌘V
  pastes.
- **Empty:** "Things you copy from now on appear here.", without the search or Clear all.
- The tab's icon is `clipboard`. The panel glows in the glow colour on this tab, or in the one
  chosen in Settings → Clipboard. Copying shows nothing in the wings.

### Search

- The bar sits left of the count and Clear all. A click in it starts typing; the list narrows with each
  letter to the texts that contain what was typed, anywhere in them, ignoring capitals and
  accents. Newest first, as before.
- If the match is too far into a text to show, the row starts just before it.
- Nothing found: "No matches". The ⓧ in the bar empties the search.
- **While the search is in use** the panel stays open when the pointer leaves. Esc, a click
  outside the panel, or clicking a row ends the search; the keyboard then goes back to the app
  it was in, so ⌘V pastes there at once.
- The search is empty again the next time the panel opens.

### What is kept

- **Anything copied as text:** a sentence, a link, a number, code. It is kept as plain text:
  pasted again from Ember it has no bold, colours or fonts.
- **Not pictures and not files.** A file copied in Finder also carries its name as text; it is
  not kept.
- The latest **50** texts, or 10, 25, 100 or 200 as chosen in Settings; a smaller number drops
  the oldest at once. The same text copied again moves to the top instead of showing
  twice.
- Not kept: text that is only spaces or line breaks, a text over 1 MB, and anything the app
  it came from marks as secret, temporary or made by itself (password managers do;
  nspasteboard.org).
- **Only in memory.** Nothing is written to disk or sent anywhere. The list is gone when Ember
  quits or Clipboard is turned off.
- **When it is turned on,** the list starts with what is on the clipboard at that moment, if
  it is text. Older copies cannot be fetched: macOS 14 and 15 do not keep them, and macOS 26
  offers other apps no way to read its own history.

### Turning it on

- **Off by default.** Off, Ember never looks at the clipboard.
- **Welcome:** a Clipboard page after Shelf, with **Not now** and **Turn on**: "Keep the text
  you copy at hand, and click it to copy it again." A note row with a lock: "It stays in
  memory, never leaves your Mac, and is gone when Ember quits. Passwords marked as secret are
  never kept."
- **Settings → Clipboard,** in the Tabs group after Shelf: the switch, **Clipboard**, with the
  same promise under it; **Keep the last** (10, 25, 50, 100 or 200 texts); **Colour**, the
  tab's glow, as on the Shelf page (both asked by the user, 2026-12-24). The switch is also in
  the Features section of the menu bar menu. Found by the
  search ("clipboard", "copy", "paste", "history").
- **After an update** from a version without it (before 1.2), Ember opens the welcome window once
  with this page alone: Not now and Turn on, no "hello", no Back and no dots (the user,
  2026-12-25: otherwise nothing tells them it exists). It closes with the answer and does not
  come back (`AppSettings.offersClipboard`).

### Where the tab sits

- **Top row:** last on the left, next to the notch (the user's choice, 2026-12-25; until then on
  the right, before the battery). As the sixth tab there it makes the standard 460 pt panel about
  41 pt wider on a 185 pt notch, only while Clipboard is on.
- **Sidebar:** after Shelf. In an order the user has already arranged, it joins the end, as
  every new tab does; in the top row, the end of the left.

## Text only, for good

Every copy is a plain string, whatever it was copied from. Pictures, files and formatted text
are not a later step: they will not be built (the user, 2026-12-24).

## Not in 1.2

Pinned items, pasting straight away (it needs Accessibility and can land in the wrong place),
leaving out chosen apps, a list that survives a restart. A demo on the website is a separate
choice; its list drops the Soon tag at release.

## How it will be built

- **Noticing a copy:** macOS sends no notice, so a timer compares the clipboard's change count
  (one number) twice a second, only while the feature is on, and reads the text only when that
  number has changed. Considered: watching for ⌘C, which misses menus and buttons and needs
  Accessibility.
- **The keyboard:** Ember's panel never takes it today. While the search is in use, and only
  then, the window may become key without making Ember the active app, as its window style
  allows. The shortcut's Esc and click-outside code (`PillController`) is used again.

### Key files

- `Ember/Clipboard/ClipboardItems.swift`: the pure rules: what is kept, the order, the limits,
  the search, a row's text.
- `Ember/Clipboard/SystemClipboard.swift`: the only code that touches the clipboard: the
  change count, the names of a copy's forms, reading, writing.
- `Ember/Clipboard/ClipboardModel.swift`: the list while Ember runs; on and off; the look
  twice a second.
- `Ember/Clipboard/ClipboardPanelView.swift`: the tab.
- `Ember/Settings/ClipboardPage.swift`: its Settings page.
- `Ember/Pill/PillController.swift` (`setTyping`), `PillWindow.swift`: typing in the panel,
  for any tab, through the `panelTyping` environment value.
- Changed: `PanelTabs.swift`, `TabArrangement.swift` (the standard place), `PanelView.swift`,
  `AppSettings.swift`, the Settings search, `OnboardingPage.swift`, `OnboardingView.swift`, `Palette.swift`,
  the menu, README.

## Risks to check first

- **Typing in the panel, and giving the keyboard back** so that ⌘V lands in the app from
  before, on macOS 14, 15 and 26. The search depends on it, so its code comes first in the plan
  (docs/plans/clipboard-history.md).
- **Apple's clipboard question.** From macOS 15.4 there is a preview, off by default, in which
  macOS asks before an app reads the clipboard. Tried with Apple's preview switch on macOS
  26.6.2, 2026-12-24:
  - Without the switch macOS does not ask. Nor does macOS 27, by other developers' tests (not
    ours): apps never asked about report always allowed, and no question comes, on 27.0.1
    (github.com/ArmmGh/topstash/issues/39) and 27.2.1 (github.com/johnny4young/gancho/pull/524,
    December 2026). macOS 27.2 removed the switch (Apple's release notes, Deprecations), so the
    question can only be tried on 15.4 to 26.
  - With it, the change count and the names of a copy's forms bring no question; reading the
    text does: "“Ember” is trying to access the pasteboard.", Allow Paste or Don't Allow Paste.
  - Ember waits inside the read until it is answered. A copy made meanwhile does not stack a
    second question on the first.
  - Allow Paste does not end it: the question came again with a later copy. Apple's header (`NSPasteboard.h`,
    `accessBehavior`): after the first question the app is on Ask, and only System Settings
    changes that to always allow or always deny.
  - **Ember does nothing about it** (the user, 2026-12-25). A guide to System Settings was built
    and taken out again: no one is asked today. Should macOS start asking, its question would
    come with new copies until the user allows Ember in System Settings → Privacy & Security →
    Paste from Other Apps; then this is worth another look (the guide is in commit a9514d6).

## Gotchas

- macOS gives the keyboard back to the app in front only when the window that has it goes
  away. Hiding the pill for that would flicker, so an invisible window takes the keyboard over
  and goes (`KeyboardRelay` in `PillWindow.swift`).
- The search field is dead until clicked: the click first asks for the keyboard
  (`panelTyping`), then the field gets the focus. Whatever removes the field (Clear all, the
  last ×, another tab, a file drag) must end the typing, or the panel stays open.
- A copy's form names are looked at before its text, so a password or a file is never read.
- A clicked row moves up when the tab next shows, or just before a newer copy joins the list,
  so the order stays the order of copying.
- Ember's own copy changes the change count too: it must not come back as a new item.
- One copy can carry several forms at once (text and a picture, from Numbers for example).
  Text counts, unless there is a file among them.

## Tests

Unit tests (`ClipboardItemsTests`, `ClipboardModelTests`, and in the pill's, tabs' and
Settings' own files):
- The rules: newest first; the same text moves to the top; the 51st drops the oldest, and a smaller limit at once; blank,
  too long, secret and file copies are not kept; a row's text; the search (capitals, accents,
  a match deep in a long text, no match).
- The pill: typed into, the panel stays open without the pointer; it closes when typing ends
  with the pointer gone; closing ends typing.
- The model, with a stand-in clipboard: it starts with the current text; off means no reading
  and an empty list; its own copy is not added again; the clicked row moves up only at the
  next opening.
- The tab's standard place in the top row and the sidebar, and in an order saved before it
  existed; off by default; Reset to Defaults; the Settings search; the welcome page's place.

By hand: copying from several apps, a password manager, typing in the search and pasting
after a click, on macOS 26 and in the macOS 14 and 15 VMs. CPU with the feature on and nothing
copied, added to docs/performance.md.
