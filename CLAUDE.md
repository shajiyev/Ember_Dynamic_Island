# Ember — project guide for Claude

Ember is a native macOS "Dynamic Island" for every Mac: a black pill that sits around the
notch (or at the top of a screen without one), glows when something is happening, and
expands into media controls, live activities and quick tools. It is intended for public,
open-source release.

## Stack
- Swift + SwiftUI, with AppKit for the notch window (borderless `NSPanel`)
- Xcode 27 project at the repo root: `Ember.xcodeproj` (settings in the text file
  `Ember.xcodeproj/project.xcproj`), sources in `Ember/`. The `Ember/` folder is synced:
  any file added there is part of the app automatically — no project-file edit needed.
- App / target name: **Ember**; bundle ID: `io.github.shajiyev.Ember`
- Build check from the terminal:
  `xcodebuild -project Ember.xcodeproj -scheme Ember -configuration Debug -destination 'platform=macOS' build`
- License: **GPL-3.0** (see LICENSE)
- Minimum macOS: **14.0** (deployment target). Developed and tested on macOS 26.
  Newer-only APIs must be wrapped in `if #available(...)`.
- Distribution: free only — DMG on GitHub Releases + Sparkle; no paid Apple Developer
  account, not notarized. Never commit a signing Team ID or keys.
- Displays: the notch, and since 1.1 any other screen (a capsule or a drawn notch, #28).
  The island's size and position are computed in one place: `Ember/Pill/NotchGeometry.swift`.

## Hard rules
- **Reusing Atoll / Boring Notch code (both GPL-3.0, like Ember):** allowed. Three levels:
  1. Same idea / same Apple APIs, written our own way → nothing needed.
  2. Snippets or functions copied/adapted into *our* files → no per-file header; covered
     by the one-line credit under License in the README ("Small portions of code are
     adapted from Atoll and Boring Notch").
  3. A whole file copied mostly as-is → keep its original copyright header intact. (Rare.)
  Never use their name/logo/icons/assets as Ember branding, and scrub copied code of their
  identifiers: bundle IDs, update-feed URLs, Sparkle keys, Discord/donation links,
  analytics, user-facing "Atoll" strings.
- **Public repo:** never commit secrets, API keys, personal paths, personal data, or
  signing credentials. No absolute `/Users/...` paths in code or docs.
- Code and docs must be readable by strangers: clear names, short files, no dead code.
- The user makes every commit. Claude prepares file list + message only.
- **Website demos follow the app's look.** Whenever the app's look changes, in any part and
  however small, and that part is shown in a demo on the website (`site/`: the hero, the
  moment cards), update the demo and its spec (docs/specs/landing-page.md) in the same work.

## Docs index (read on demand)
- `docs/vision.md` — what & why, users, goals, non-goals
- `docs/architecture.md` — modules, data flow, patterns
- `docs/roadmap.md` — **Current status** at top, then milestones
- `docs/features.md` — feature inventory + status
- `docs/decisions.md` — dated decision log
- `docs/performance.md` — what Ember costs the Mac, measured, and what was fixed
- `docs/specs/` — one design spec per milestone/feature (what and why, agreed before planning)
- `docs/plans/` — one implementation plan per feature

## Project-specific checkpoint items
- Confirm no secrets / personal paths in the diff (`git diff --cached | grep -i -E "users/|api[_-]?key|token|secret"`).
- If a new permission (Accessibility, Calendar, Camera…) was added, document it in README.
- Note the macOS version the change was tested on.
- If the app's look changed, check every website demo that shows that part (see Hard rules).
- If a user would notice the change (a fix, an improvement, something new), add one line in
  plain words to the next release's notes, `docs/releases/<next version>.md`, under Fixed,
  Improved or New. Start the file if it does not exist yet.
