---
name: store-screenshots
description: Build App Store and Google Play listing screenshots locally from a Flutter app's real screens, rendered by headless Chrome from one config file into numbered style variants with iOS and Android sets. Covers sourcing screens from goldens or a simulator, a slanted hero, lifted UI cards, screen-free feature frames for security or a card, copy and security-disclosure rules, and re-rendering when the app changes. Use when asked for store screenshots, listing images, App Store or Play Store marketing frames, or a refresh of existing ones.
---

# Build store screenshots

Screenshots live in one shared workspace outside every app repo, so each app gets its own output
folder beside the others and no app carries marketing images in git:

```
store-screenshots/                 # next to the app folders, e.g. ../store-screenshots from an app
  frame.html  render.sh  preview.html   # the engine, copied once from this skill's assets/
  <app>.json                       # one config per app, written by the agent
  output/<app>-screenshots/<variant>/<size>/NN.png  and  .../<variant>/overview.png
```

Everything renders on the machine; nothing is uploaded to a design service, and every frame shows
the app's real UI.

Design guidance and the reasons behind it are in `references/design.md`; every config field is in
`references/config.md`. Read both before writing the config.

## 1. Agree the brief
Ask only what the code cannot answer, and state defaults for the rest:
- **Platforms and sizes.** Default: iPhone 6.9″ at 1290×2796 and Android phone at 1080×1920. Store
  specs change; confirm against App Store Connect's and Play Console's current screenshot pages
  before adding a size.
- **How many variants** to choose between. Default one, in the `panorama` style.
- **Is the product regulated** (finance, health, gambling, crypto)? Then the copy rules in step 4
  are mandatory, and the app's own copy or compliance agent, if it has one, reviews the result.
- **Where the workspace is.** Reuse an existing `store-screenshots/` workspace if one sits beside
  the app; otherwise create it there. Never put it inside the app's repo unless the user asks.

## 2. Source the raw screens
Use portrait phone captures of the screens that sell the app, filled with seeded or demo data —
never a real customer's account, name or balance.

1. **Goldens first.** `grep -rln matchesGoldenFile test/` finds a capture suite. Its PNGs are
   ideal: deterministic, no status bar, light and dark. Set `"statusBar": "draw"`.
2. **Otherwise the simulator or emulator**, on a debug flavor with test data:
   ```sh
   xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
   xcrun simctl io booted screenshot <workspace>/shots/<app>/home.png
   adb exec-out screencap -p > <workspace>/shots/<app>/home.png
   ```
   These include the system status bar, so set `"statusBar": "included"`.

Look at every candidate before choosing it. Reject one that shows a test-only banner, an error or
failed state you would not advertise, or a figure the copy rules below forbid.

## 3. Plan the frames
Five to eight frames per variant. The first two carry the listing, because they are all most
people see:
1. **Hero** — `"kind": "hero"`, the home screen on one slanted phone, with the broadest promise.
2. **Trust** — `"kind": "feature"` with the shield visual and three or four feature labels.
3. **Core features**, one idea per frame, each a `phone` frame with a `pop` lifting the one card
   that proves the headline. A product with a signature object (a card, a pass, a ticket) can show
   it as a `feature` frame with a `crop` visual instead of a phone.
4. **Close** with history, insights or support.

Headlines: two short lines, one accent word in `<em>`, eyebrow of one to three words.

## 4. Copy and disclosure rules
These hold for every app; a regulated product adds its own rules from its `AGENTS.md` or context.
- **No promised outcomes** — no guaranteed returns, "risk-free", "100% safe", "safeguarded".
- **No rates, prices, minimums or fees** in headlines, labels or visible on a lifted card. A screen
  that shows them is fine inside the phone only if the product's own rules allow it.
- **A security frame names features, never mechanisms.** List what a user sees ("PIN to approve
  payments", "Biometric sign-in", "Verified accounts", "Locks when you step away"). Never show a
  security screen, a setting's current state, a timeout, a device list, or any check that runs out
  of sight (root or jailbreak detection, fraud scoring, rate limits) — that is a map for an
  attacker.
- **Only claim what the app does today.** Check each label against the code. Avoid "every payment"
  when a setting can turn the behaviour off.
- **No third-party badges or regulator claims** unless the user supplies the exact wording.
- **Platform words.** Use `{ "ios": "Face ID and Touch ID", "android": "Fingerprint and face unlock" }`
  for anything the platforms name differently.

## 5. Write the config and render
```sh
WS=../store-screenshots                                   # the shared workspace
mkdir -p "$WS"
cp <this skill>/assets/{frame.html,render.sh,preview.html} "$WS/"   # once; refresh to pick up engine fixes
cp <this skill>/assets/config.example.json "$WS/<app>.json"
chmod +x "$WS/render.sh"
```
- **Name:** `"name"` sets the output folder; it defaults to `<app>-screenshots` from the file name.
- **Brand:** the app's primitive colours — `lib/core/constants/app_color.dart` in a kit app, or
  wherever its theme defines them. Every colour is `#RRGGBB`; the engine appends alpha to it.
- **Font:** the family and weight files from `pubspec.yaml`'s `fonts:`, with paths relative to
  the workspace, such as `../<app>/assets/fonts/...`. Without one the system font is used.
- **Shots:** paths relative to the workspace, such as `../<app>/test/screens/goldens/light/home.png`.
- **Pops and crops** use the raw screenshot's pixels. Find a card's y range with
  `python3 <this skill>/scripts/card-edges.py <shot.png> <x>`, then nudge and re-render.

```sh
"$WS/render.sh" <app>.json         # every variant; or: render.sh <app>.json 2 to redo one
```
It needs Chrome or Chromium (`CHROME=/path` overrides the lookup) and `python3`. Each variant also
writes `overview.png` — the set side by side, as the store shows it. Rendering overwrites that
app's variant folders, so render an approved variant again only on purpose.

## 6. Review before showing the user
Open every PNG at full size and every overview, and fix before reporting:
- No headline wraps to a third line or runs into the visual.
- A lifted card leaves no ghost of itself; chips and labels do not cover the screen's key content.
- Nothing is clipped at either size; Android is shorter, so check it separately.
- The panorama lines up across neighbouring frames.
- Every label passes step 4. For a regulated app, run its copy agent over `config.json`.

## 7. Hand over
Report the folder per variant and size, the frame order, and anything you left unresolved — a
claim that needs a regulator's wording, a screen that shows a platform-specific string on the
other platform. When the user picks variants, delete the others from `output/<app>-screenshots/`
and from the config only with their go-ahead. When the app's screens change, regenerate the
goldens or captures and rerun `render.sh`; the config does not change unless the copy does.
