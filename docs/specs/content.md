# Content: what we say about Ember

Status: **agreed 2026-11-30.** Agreed with the user, section by section: who we write for,
the core message and voice, the hero and the moment cards (2026-11-18); re-checked against
docs/features.md and the rest of the page confirmed (2026-11-30). Next: the redesign's look
and motion in docs/specs/landing-page.md.

## Goal

One place that answers "what do we say about Ember?": the words of the landing page, the
README's tone, the "What's new" page and, later, the promo videos all come from here. The
landing page spec (docs/specs/landing-page.md) covers look and motion only and points here
for every word.

Why: the app keeps gaining features, and what matters to a visitor is what each one adds
for them, not a list of features. The page must also say the thing that sets Ember apart
(docs/vision.md, "Make it yours"): the user decides what Ember does and how it looks.

## Who we write for

- **Main reader:** a Mac owner who has never used a notch app, often not technical.
  The first wide release is through the author's university, to students of every major.
  If they understand the page, everyone does.
- **Second reader:** people who already know notch apps. They get no separate text: the
  "Make it yours" section and Good to know (free, open source, private) are their reason.

## The core message: three beats, in this order

This is the backbone of the page and of every video.

1. **Your notch can do things.** The black notch you already have becomes a small, living
   space: it lights up when something happens and opens into quick tools. "Dynamic
   Island" is used once, as the anchor, because most iPhone owners know the word.
2. **Here is what it does in your day.** The moment cards.
3. **And it is yours.** Keep what you need, turn off the rest: glow or no glow, everything
   or only the shelf.

Then the supporting facts: free, open source, private, light on the Mac.

## Voice

- Plain words, short sentences, spoken to "you".
- No insider words on the page: not "live activity", "notarized", "API" (except where the
  install steps need them).
- Show, don't boast: every claim sits next to a demo that proves it.
- Honest: only what is built is described as there; anything else is marked "Coming".

## The page, top to bottom

Every section below is agreed. Small polish while building is fine; a change of meaning
comes back here first.

### Hero (agreed)

- **Headline:** "Every Mac needs a spark." (2026-12-21: "notch" became "Mac" now that Ember
  works on any Mac. "Spark" was capitalised, then lowercase again the same day: a capital S
  read as Readdle's Spark mail app.) Before: "Every notch needs a spark." Kept, with its spark animation (the user's
  choice over "Your notch can do more." and "Meet your MacBook's Dynamic Island.").
- **Subline** (it has to say what Ember is): "A free, open-source Dynamic Island for your
  Mac."
- **No scene** (decided 2026-12-03): the Mac screen with the pill at rest and its glow,
  still. Every scene would show a feature, and the moment cards below show each one; the
  subline says what Ember is, and the first card proves it one scroll down.
- **Good to know**, four facts with bold lead-ins:
  - **Free and open source.** No ads, no account, no catch.
  - **Private.** Nothing leaves your Mac.
  - **Any Mac, notch or not.** macOS 14 or later. (Since 1.1; before, MacBooks with a notch.)
  - **Light on battery.** Almost no power at rest. (docs/performance.md: 0.00 % CPU at rest
    and while a song plays in the wings.)

### Moment cards (agreed)

Heading: "What your notch can do." Each **main feature** gets a card whose title is a
moment from someone's day, with the feature's name small. Small features get no card of
their own (the user's choice: they are bonuses, not stories); they are in the full list
under the cards.
The most widely recognised moment comes first, because many visitors never swipe far.
The cards are skippable, in the style of getcanopy.pro's highlights (layout and motion are
for the landing page spec), each with its own demo of the real pill.

0. **Glow** (first, asked by the user 2026-12-04: the glow is what makes Ember Ember):
   "Light it your way." Rose, blue, white or any colour you like, as bright or soft as you
   want. Rather not have it? One click and the notch stays plain black.
1. **Music:** "See what's playing at a glance." The song sits by the notch in its cover's
   colour, and the next one's name drops down as it starts. Open it to jump to any second.
   (Changed 2026-12-04 from "Pause the song without leaving your work.": the keyboard
   already pauses; the feature is for seeing the song, its changes, and jumping in it.)
2. **File shelf:** "Group project files, one drop away." Drop files on the notch to keep
   them handy, drag them where they go, or AirDrop them to your phone. New screenshots
   land there too.
- **Clipboard** (after File shelf, 2026-12-25, for 1.2): "Copied something else? The first one's
  still here." Ember keeps the last texts you copied in the notch: click one, then paste it.
  They stay on your Mac and are gone when Ember quits. Turn on Clipboard in Settings.
3. **Timer:** "Work in sprints." (changed by the user 2026-12-05 from "Study in 25-minute
   sprints.") Start a countdown from the notch and watch it
   tick beside it, with a chime when time's up.
4. **Calendar:** "Alerts before your next event." A gentle heads-up by the notch
   with a soft sound; today's events and reminders are one hover away.
5. **Keep awake:** "Close the lid, keep it working." Keep your Mac awake for half an
   hour, a few hours or until you stop it, right from the notch. Turn on "Also with the lid
   closed" in Settings, and it keeps working with the lid shut too (macOS asks for your
   password). (Moved before Calendar by the user, 2026-12-06; back after it 2026-12-12,
   to follow the panel's tab order.)
Dropped 2026-12-07 (the user's choice, like Canopy): a sixth card, "And the little
things". Its lines (the battery, volume and brightness, the song's name, the panel opening
where you left it, ⌃⌥N) are in the full list instead.

Under the cards: **Explore everything Ember does**, which opens the full list: Music, Your
Mac, Tools and Extras, a bold name and one line each, Clipboard history and Color picker
marked Soon, and last "**Missing something?** Ideas and suggestions are welcome. **Tell
us** what you'd like Ember to do next." (the feedback email). The words are in
docs/specs/landing-page.md, "Everything Ember does".

### Make it yours (agreed)

Straight after the cards.

- **Heading:** "Make it yours."
- "Ember does as much or as little as you like. Every feature has its own switch, so keep
  only the shelf if that's all you need. Love the glow? Pick its colour. Rather not? Turn
  it off, and the notch stays plain black."
- Examples, each built (the glow left out on 2026-12-04: the Glow card shows it): each
  feature on or off · open
  on hover, or only on a click or the shortcut · the panel's width, and a look for Music
  and Timer · tabs down the side or along the top · hide Ember in screenshots and
  full-screen apps. (Left out as too small for newcomers: which tab opens first, arranging
  the Music buttons.)
- Demo idea, for the design: features switching off one by one until only the shelf is
  left.

### Privacy (agreed)

Heading "Safe to open. Private by design." with three cards:

- **Why macOS warns you the first time:** unchanged from today's page.
- **Why it asks for permissions** (2026-12-07, the user's choice: the features that need
  one are not listed; the README keeps that list): "Some features need macOS's permission.
  Ember asks only when you turn on the feature that needs it, during setup or later in
  Settings. Say no, and only that feature stays off. You can change your mind any time in
  System Settings → Privacy & Security."
- **What stays on your Mac: everything:** "The Ember app has no account, no analytics and
  no tracking. Your music, calendar and files are read on your Mac, shown in the notch,
  and never sent anywhere. The app only goes online for a daily update check from
  getember.online, which sends nothing about your Mac, to download updates from GitHub,
  and to fetch the cover of the song Spotify is playing." ("The app", 2026-12-05: the site
  counts its visits.)

### FAQ (agreed)

In this order; unchanged answers stay as on today's page.

- **What is Ember?** Unchanged.
- **Which Macs does it work on?** Unchanged.
- **How do I install it?** (built 2026-12-07, while the site's Download is off) "Download
  Ember from GitHub Releases (Ember.dmg), drag it into Applications, and open it. The
  first time, macOS asks you to confirm: the three steps under Light up your notch show
  how." Once the Download goes live: "Download it here" again.
- **Does it cost anything?** Unchanged.
- **Can I turn off what I don't need?** (new) "Yes. Every feature has its own switch in
  Settings, and so does the glow. Turn off everything but the shelf, and that's all Ember
  does."
- **Will it slow down my Mac or drain the battery?** (built 2026-12-07, chosen by the user
  over the earlier draft) "Barely. Measured on a MacBook Pro, Ember uses no CPU at rest or
  while a song plays in the wings, and about 0.2% with a timer running. It only redraws
  when something changes."
- **How does it update?** "Once a day Ember checks getember.online for a new version and
  asks before installing it, then downloads it from GitHub. The check sends nothing about
  your Mac."

### What's new (agreed)

- A small section before the closing, heading "What's new": "Ember keeps getting better.
  See every update →", which opens `getember.online/updates` in a new tab. Hidden until
  1.0 ships.
- **The updates page:** newest first; each release has its version, date and a one-line
  headline, then items in the "You can now…" voice; small fixes grouped under "Smaller
  fixes". First entry, Ember 1.0: "Your notch, lit up for the first time." You can now see
  and control what's playing in Music and Spotify · keep files on a shelf in the notch and
  AirDrop them · run a timer and see it count down by the notch · get a heads-up before
  your next event · keep your Mac awake, even with the lid closed. Chosen over GitHub Releases because non-technical visitors should land on a
  page that looks like Ember, not on a developer site.
- The in-app update window shows the summary and a button to this page (since 2026-12-24; docs/specs/auto-updates.md).

### Closing (agreed for now)

- **Heading:** "Light up your notch.", with its burning letters.
- **Intro:** "Ember is out. Download it free for any Mac with macOS 14 or later, then follow
  the three steps below."
- **Buttons:** Download for macOS first, as the main rose button; GitHub second.
- **The three steps on the fuse:** unchanged (Download · Drag to Applications · Open
  Anyway).
- **Outro:** "Then Ember says hello in the notch and walks you through the glow and each
  feature. Turn on what you want and leave the rest."
- Switched on in the rework's last step, once 1.0 is out (docs/specs/landing-page.md).

## For the videos

The three beats and the cards are the storyline: one scene per card, in the cards' order,
ending on "Make it yours". Scripts come later.

## Out of scope

- The page's look, layout and motion: docs/specs/landing-page.md.
- Testimonials, donations, a live star count: later, when the user asks. The interactive
  Mac view: dropped 2026-12-07.

## Key files

`site/index.html` (the page, built 2026-12-04 to 12-07) and `site/updates/` (What's new).

## Gotchas

- Words describe only what is built; re-check against docs/features.md before publishing,
  because the app changes faster than the site.

## Tests

None for the words; the page's own tests are listed in docs/specs/landing-page.md.

## Last updated

2026-11-27: written from the 2026-11-18 discussion and paused.
2026-11-30: resumed; checked against docs/features.md (Keep awake card, the shortcut in
the little things, Make it yours brought up to date) and every remaining section agreed.
2026-12-03: the hero has no scene (the pill at rest on the Mac screen).
2026-12-07: the little things card dropped for the full list under the cards.
