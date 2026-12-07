# Fido brand

The reference for how Fido looks and sounds. The logo files live in [`docs/brand/`](brand/), and the colours are mirrored as named colours in the app's asset catalogue, so the doc and the app can't drift apart.

## The name

Fido was previously called Ceridwen. The name has three meanings:

- **FIDO** was the flight dynamics officer in NASA's Mission Control.
- ***Fido*** is Latin for "I trust", which is the privacy promise.
- **The dog**: a loyal working dog that fetches what you need and keeps your secrets. A working dog, not a puppy.

## What Fido is

A private AI assistant for the Mac. Fido runs local models through Ollama, with no LLM API at all, and has memory, skills and tools. It's the people's agent: everything you need to get real work done, and nothing more. Arch, not Windows-with-bloatware.

**The promise, worded precisely:** the model runs on your machine, and your conversations and memory never leave it. Fido only goes online when a tool you asked for needs to.

## Handles and domains

- Domain: **askfido.app** (registered December 2026, renews each December). There's no site yet.
- Instagram: **@askfido**

## Voice

Fido is a co-worker, half librarian and half tutor. It's plain, capable, quiet and honest, and it never sounds corporate, bloated or like big-AI marketing. It's British English throughout.

## Logo

A sighthound looking left, drawn in one even line weight: folded ears, angled happy eyes, a six-sided nose, and a neck that runs off the bottom of the tile.

| File | Use |
| --- | --- |
| `brand/fido-icon.svg` | Primary mark: ink on a mustard tile |
| `brand/fido-icon-dark.svg` | Cream on an ink tile, for dark backgrounds |
| `brand/fido-icon-small.svg` | Heavier line weight, for 32px and below |
| `brand/fido-mark.svg` | Lines only in ink, on a transparent background |
| `brand/fido-mark-cream.svg` | Lines only in cream, for dark backgrounds |
| `brand/fido-icon-1024.png` | Raster preview for social posts and the README |

Rules:

- Don't redraw, stretch or rotate the mark, and don't change its line weight. The small variant is the only exception.
- At 32px and below, use the small variant. The standard lines get too thin to read.
- The mark is designed to be cropped: the neck always runs off the bottom edge.
- Leave clear space around the tile equal to at least a quarter of its width.

## Colour

| Name | Hex | Asset catalogue | Use |
| --- | --- | --- | --- |
| Mustard | `#EDCD5F` | `FidoMustard` | The one accent: the logo tile and key moments only |
| Ink | `#111110` | `FidoInk` | Text, lines, dark backgrounds |
| Cream | `#F2ECDF` | `FidoCream` | Light backgrounds, text on ink |

Ink on mustard and cream on ink both pass WCAG contrast comfortably. Mustard on cream does not (about 1.3:1), so never use mustard for text or icons on cream.

The app UI is ink and cream. Mustard is a highlight, not a theme colour, which is why it isn't set as the app's `AccentColor`.

## Type

**Fraunces** for everything: the wordmark, headings, replies and the UI. It's free under the SIL Open Font License, so it can be bundled in the app (ship the licence file with it). Get it from Google Fonts as the variable font, which includes the weight, optical size (`opsz`) and `WONK` axes.

- Keep optical sizing automatic, so small text gets sturdier letterforms and large text gets sharper ones.
- Turn `WONK` on (1) for the wordmark and headings only, where its quirky letters give character. Leave it off for body text and UI.
- Use real bold from the weight axis, never a faked bold.
- Code stays in SF Mono.

| Use | Size | Notes |
| --- | --- | --- |
| Wordmark (sidebar) | 26 | `WONK` 1 |
| Reply heading | 28 | `WONK` 1, regular weight |
| Body, messages, input | 17 | Line height 1.55 |
| Sidebar threads, window title | 15 | |
| Status line ("Thought for 12s") | 14 | Italic, muted |
| Section labels | 12 | Uppercase, letter-spacing 0.06em, muted |
| Inline code | 15 | SF Mono |

## In the app

- `FidoMark` in `Assets.xcassets` is the line mark as a vector template image. In SwiftUI it takes the foreground colour: `Image("FidoMark").foregroundStyle(Color("FidoInk"))`.
- `Color("FidoMustard")`, `Color("FidoInk")` and `Color("FidoCream")` are the brand colours.
- The app icon is `app/Fido/Fido/AppIcon.icon`, an Icon Composer file built from `brand/icon-composer/fido-lines.svg`. Xcode generates every size and appearance from it, plus fallback icons for older macOS. To edit it, open the file in Icon Composer (Xcode → Open Developer Tool → Icon Composer).

| Appearance | Background | Lines |
| --- | --- | --- |
| Default | Mustard `#EDCD5F` | Ink `#111110` |
| Dark | Ink `#111110` | Cream `#F2ECDF` |
| Mono (Clear and Tinted) | Set by the system | White |
