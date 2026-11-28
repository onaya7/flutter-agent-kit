# config.json reference

`assets/config.example.json` exercises every field. Paths are relative to the workspace folder that
holds `render.sh`, so an app's files are reached through `../<app>/`.

## Top level

| Field | Default | Meaning |
|---|---|---|
| `name` | `<file name>-screenshots` | The folder under `output/` this app's variants render into |
| `brand` | an indigo placeholder palette | Colours, all `#RRGGBB`; a variant may override any of them with its own `brand` |
| `font` | system font | `{ "family": "...", "files": { "<weight>": "<path>" } }`; supply 500, 700 and 800 at least |
| `statusBar` | `"draw"` | `"draw"` paints a 9:41 status bar above screens captured without one; `"included"` when the captures already have it |
| `sizes` | iOS 6.9″ 1290×2796 and Android phone 1080×1920 | `[{ "name", "platform": "ios" \| "android", "w", "h" }]`; `name` is the output folder |
| `variants` | — | `{ "<name>": { "style", "brand"?, "frames": [...] } }`; the name is the output folder, usually `1`, `2`, `3` |

## brand

| Key | Used for |
|---|---|
| `primary` | Glows, tick circles, the `alternating` primary background |
| `accent` | The `<em>` word and eyebrow on dark backgrounds, the panorama ribbon, the shield's highlight |
| `deep` | The `alternating` deep background, ink on light backgrounds, chip text |
| `paper` | The `alternating` light background |
| `night` | The `dark` style's background |
| `panorama` | Three stops of the `panorama` gradient, darkest first |

## Styles

| Style | Look | Phone |
|---|---|---|
| `panorama` | One gradient with a ribbon running across every frame, centred copy with an eyebrow | Framed |
| `alternating` | Backgrounds cycle primary, paper, deep; left-aligned copy with a supporting line | Framed, offset right |
| `dark` | Near-black with a soft glow, quiet centred copy, no eyebrow | Frameless, rounded screen |

## Frames

Every frame takes `headline` (HTML; wrap the accent word in `<em>`, break lines with `<br>`), and
optionally `eyebrow`, `sub` and `note` (a disclaimer at the foot, over a fade).

| `kind` | Fields | Shows |
|---|---|---|
| `phone` (default) | `shot`, `pop`?, `chips`?, `chipsAt`? | The screen on a phone below the copy |
| `hero` | `shot`, `tilt`? (degrees, default `-11`) | The screen on one slanted phone |
| `feature` | `visual`, `items`, `layout`? | A visual and a list of features; no screen |

**`pop`** lifts a region of the shot, enlarges it and blanks the original spot:
`{ "x", "y", "w", "h" }` in raw shot pixels, `r` corner radius in shot pixels, `scale` (1.08–1.3),
`rot` degrees, `dx`/`dy` offset in 1290-wide units, `bare: true` for a region with its own
background such as a card image.

**`chips`** are strings, or `{ "ios", "android" }` pairs, stacked over the left of the phone;
`chipsAt` is how far down the visible phone they start (0–1, default 0.42). In `alternating` a
frame with chips moves its phone right to make room.

**`visual`** is `{ "type": "shield" }` or `{ "type": "crop", "shot", "x", "y", "w", "h", "r", "tilt"? }`.
A crop is shown large, in perspective, with a shadow — a card or pass, not a full screen.

**`items`** are strings or `{ "ios", "android" }` pairs. `layout: "row"` sets one or two-word items
as a row of small pills (a hero summary); the default is a stacked list with ticks.
