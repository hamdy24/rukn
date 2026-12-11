---
name: Rukn
description: Calm clinical luxury / editorial — warm oat ground, emerald accent, airy cards, tabular figures, bilingual EN/AR.
colors:
  primary: "#1A6B51"
  on-primary: "#FFFFFF"
  primary-container: "#A6F2D1"
  on-primary-container: "#002116"
  secondary: "#994615"
  secondary-container: "#FFDBCB"
  tertiary: "#773632"
  accent: "#C8703C"
  success: "#1F6E4A"
  warning: "#945408"
  info: "#2A5C6B"
  error: "#BA1A1A"
  background: "#FCF9F3"
  surface-container-lowest: "#FFFFFF"
  surface-container-low: "#F6F3ED"
  surface-container: "#F0EEE8"
  surface-container-high: "#EBE8E2"
  on-surface: "#1C1C18"
  on-surface-variant: "#3F4944"
  outline: "#6D7571"
  outline-variant: "#BEC9C2"
  dark-primary: "#8AD6B6"
  dark-background: "#131410"
  dark-surface-container-lowest: "#0E0E0B"
  dark-on-surface: "#E5E2DC"
  dark-on-surface-variant: "#BEC9C2"
typography:
  display: { fontFamily: "Outfit", fontSize: "34px", fontWeight: 600, lineHeight: "40px", letterSpacing: "-0.4px" }
  display-mobile: { fontFamily: "Outfit", fontSize: "28px", fontWeight: 600, lineHeight: "34px", letterSpacing: "-0.3px" }
  headline-lg: { fontFamily: "Outfit", fontSize: "22px", fontWeight: 600, lineHeight: "28px", letterSpacing: "-0.2px" }
  headline-md: { fontFamily: "Outfit", fontSize: "18px", fontWeight: 600, lineHeight: "24px", letterSpacing: "-0.1px" }
  title-md: { fontFamily: "DM Sans", fontSize: "16px", fontWeight: 600, lineHeight: "22px" }
  body-md: { fontFamily: "DM Sans", fontSize: "14px", fontWeight: 400, lineHeight: "20px" }
  body-sm: { fontFamily: "DM Sans", fontSize: "12px", fontWeight: 500, lineHeight: "16px" }
  label-lg: { fontFamily: "DM Sans", fontSize: "14px", fontWeight: 600, lineHeight: "20px" }
  label-sm: { fontFamily: "DM Sans", fontSize: "12px", fontWeight: 600, lineHeight: "16px", letterSpacing: "0.1px" }
  mono-md: { fontFamily: "DM Mono", fontSize: "14px", fontWeight: 500, lineHeight: "20px" }
  arabic: "Cairo (replaces Outfit / DM Sans in every role under ar)"
rounded: { sm: "8px", DEFAULT: "12px", md: "16px", lg: "24px", full: "9999px" }
spacing: { gutter-xs: "4px", gutter-sm: "8px", gutter-md: "12px", gutter-lg: "16px", gutter-xl: "24px", page-margin: "16px", section: "20px" }
motion: { state-change: "160ms", surface-enter: "260ms", easing: "cubic-bezier(0.22, 1, 0.36, 1)" }
elevation:
  shadow-sm: "0 1px 2px rgba(0,0,0,.05), 0 1px 3px rgba(0,0,0,.10)"
  shadow-md: "0 4px 6px -1px rgba(0,0,0,.10), 0 2px 4px -2px rgba(0,0,0,.10)"
components:
  button-primary: { background: "{colors.primary}", text: "{colors.on-primary}", radius: "{rounded.full}", min-height: "44px", typography: "{typography.label-lg}", shadow: "{elevation.shadow-sm}" }
  card-surface: { background: "{colors.surface-container-lowest}", radius: "{rounded.md}", padding: "{spacing.gutter-lg}", shadow: "{elevation.shadow-sm}" }
  chip-filter: { selected: "{colors.primary}", unselected: "{colors.surface-container-lowest}", radius: "{rounded.full}", min-height: "36px", typography: "{typography.label-sm}" }
  status-pill: { in-stock: "{colors.primary-container}", low-stock: "{colors.secondary-container}", out-of-stock: "{colors.error-container}", radius: "{rounded.full}", typography: "{typography.label-sm}" }
  input-field: { background: "{colors.surface-container-low}", border: "{colors.outline-variant}", radius: "{rounded.DEFAULT}", min-height: "48px", label: "{typography.label-sm}", text: "{typography.body-md}" }
  nav-dock: { background: "{colors.surface-container-lowest}", radius: "{rounded.full}", max-width: "358px", bottom-inset: "16px", shadow: "{elevation.shadow-md}" }
---

# Design System: Rukn — Official Design System

## Overview

**Creative North Star: calm clinical luxury with an editorial hand.** Rukn is a
household inventory, price-tracking and shared-shopping app used one-handed in a
supermarket aisle. The Official Design System replaces the earlier "khatt &
mistara" world wholesale: warm oat ground (`#FCF9F3`), deep emerald primary
(`#1A6B51`), airy white cards with `shadow-sm`, generous 16px page margins and
a strict 4/8/12/16/24 spacing scale. Nothing shouts; hierarchy comes from
type role, tonal containers and whitespace.

Token values are byte-verified from the per-screen Tailwind config
(md5 `295F81E9F080364793355B1673D84564`, identical across Batches 1–8) and the
Official DS manifest. `lib/core/theme/app_theme.dart` is the Dart source of
truth; this file and `.impeccable/design.json` are its documentation mirrors.

**Key characteristics**

- Emerald primary + oat ground in light; warm charcoal + lifted mint in dark.
- Outfit headlines, DM Sans UI, DM Mono figures; Cairo replaces both Latin
  faces under `ar` (RTL mirrors the whole layout).
- Rounded surfaces: 8 / 12 / 16 / 24 / full — cards use 12 or 24, chips and
  buttons are pills.
- Elevation is restrained: `shadow-sm` on cards/buttons, `shadow-md` only on
  the floating nav dock and confirmation surfaces.
- Motion is cushioned: 160 ms state changes, 260 ms surface entry,
  `cubic-bezier(0.22, 1, 0.36, 1)` — never bouncy.
- **Western digits everywhere** (`0-9`) in both locales for money, quantities,
  dates and invite codes; money always renders `<number> <CODE>` with the
  explicit per-Space currency.

## Colors

Light roles: primary `#1A6B51`, secondary `#994615`, tertiary `#773632`,
accent `#C8703C`, success `#1F6E4A`, warning `#945408`, info `#2A5C6B`,
error `#BA1A1A`. Neutrals climb from the oat background `#FCF9F3` through
`#F6F3ED` / `#F0EEE8` / `#EBE8E2` to pure white surface-container-lowest;
text is `#1C1C18` with `#3F4944` for secondary copy, outlines `#6D7571` /
`#BEC9C2`.

Dark roles invert: primary `#8AD6B6`, background `#131410`, lowest surface
`#0E0E0B`, text `#E5E2DC` / `#BEC9C2`. Status pills are tonal containers:
primary-container for IN STOCK, secondary-container for LOW STOCK,
error-container for OUT OF STOCK; priority uses solid secondary for URGENT,
surface-container for ESSENTIAL, quiet surface-container-low for OPTIONAL.

**Named rules**

- **The Emerald Rule.** Emerald marks committed actions and active navigation;
  it never becomes decoration on inert chrome.
- **The Tonal Rule.** State is a container fill + matching on-color, never a
  bare outline or a saturated border.
- **The Digit Rule.** Western digits + explicit currency code in both locales;
  use `formatMoney` / `moneyDigits` / `AppTheme.tabular` rather than `toString()`.

## Typography

Ten roles map onto the Material `TextTheme` by name (see `AppTheme`'s header
table): display-lg 34/40 → `displayLarge`, display-lg-mobile 28/34 →
`displayMedium/Small`, headline-lg 22/28 → `headlineLarge`, headline-md 18/24 →
`headlineMedium/Small`, title-md 16/22 → `titleLarge/Medium`, mono-md 14/20 →
`titleSmall` (read through `AppTheme.monoMdOf`), body-md 14/20 →
`bodyLarge/Medium`, body-sm 12/16 → `bodySmall`, label-lg 14/20 → `labelLarge`,
label-sm 12/16 → `labelMedium/Small`. Outfit carries display/headline, DM Sans
title/body/label, DM Mono figures. Arabic uses Cairo in every role except mono.

**Named rule:** use the role, not a one-off `fontSize`. A new size needs a new
design token.

## Layout

390 px is the design canvas but the app is constraint-based, never fixed-width:
16 px page margins, 12 px gutters between controls, 20 px section spacing.
Touch targets are 44–48 px minimum. Four ledger destinations live in one
floating pill dock (`max-width: 358px`, `bottom: 16px` + SafeArea); every
scrollable page adds `NavDock.clearanceOf(context)` bottom padding so the last
row clears it. Sub-surfaces (settings, detail, checkout) are pushed over the
shell and use a back circle instead of the dock. Arabic mirrors rows, chips and
chevrons; charts, money and codes stay LTR-pinned.

## Elevation & Shapes

`shadow-sm` = two 1–3 px black shadows at 5–10% alpha; `shadow-md` = the Tailwind
default used only on the dock and confirmation bars. Radius grows with surface:
8 (small marks), 12 (design `DEFAULT`: item cards, chips, banners), 16
(`rounded-md` in code: cards, dialogs), 24 (`rounded-lg`: hero/empty cards),
full (buttons, pills, avatars). Borders are 1 px hairlines in
`outlineVariant`, never gradients.

## Components

- **PillButton** — 44 px min, pill radius, four variants: primary (solid +
  shadow-sm), secondary (primary-container), tertiary (surface-container),
  destructive (error). Disabled = surface-container-high at 60%.
- **PillChip** — 36 px min; selected solid primary/secondary, unselected quiet
  low surface with (or without) shadow-sm.
- **LedgerCard** — white surface, radius 24, padding 16, gap 8, shadow-sm.
- **InputField** — persistent label above, 48 px field on `surfaceContainerLow`,
  12 px radius, error recolors label/border; `suffixIcon` carries currency.
- **StatusPill / PriorityBadge** — tonal fills + 14/12 px icons, uppercase
  status words (Cairo unaffected by `toUpperCase`).
- **Banners** — success / offline / error tonal containers, 12 px radius,
  leading icon + body-sm copy.
- **NavDock** — floating four-item pill, active item expands to icon + label.
- **EmptyLedger / CornerArt** — centered linework + headline-md + body + one
  pill action.
- **DismissibleHint** — contextual hint band with persistent per-flag dismissal.
- **Checkout sheet** — drag handle, item header, inline price/qty validation,
  resulting-status preview, Cancel / Confirm; lifted above the dock slot.

## Do's and Don'ts

**Do** read tokens from `AppTheme` / ARB, keep every state inside the design's
component set, mirror in RTL, and format all figures with the digit rule.

**Don't** reintroduce the carmine/ink/gold palette, Arabic-Indic digits,
fixed 390 px widths, one-off font sizes, heavy borders, or hand-flipped
chevrons. Don't ship a user-facing string that exists only in one locale.

## Status

Stages 1–8 of the approved UI migration are implemented. Repository docs
(`DECISIONS.md`, `extras/`) are the scope/progress source of truth; design
deviations deferred at earlier stages are listed in `extras/STAGE_BREAKDOWN.md`.
