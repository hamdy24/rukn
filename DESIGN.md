---
name: Rukn
description: Household ledger on the calligrapher's mistara — ruled rows, rubricated headings, stamp-like state marks.
colors:
  rubric-carmine: "#A32B33"
  rubric-carmine-dark: "#D98A90"
  gold-leaf: "#A97C2F"
  paper: "#F4F3F0"
  paper-raised: "#ECEAE4"
  paper-text: "#E8E6E0"
  paper-text-soft: "#A3A5AF"
  ink: "#20232B"
  ink-soft: "#565A66"
  ink-ground: "#17181C"
  ink-ground-raised: "#212228"
  rule: "#CFCCC4"
  rule-dark: "#3A3B42"
  stock-in: "#2E6B4F"
  stock-low: "#8A6100"
  stock-out: "#A32B33"
typography:
  display:
    fontFamily: "Amiri, serif"
    fontSize: "36px"
    fontWeight: 700
    lineHeight: 1.2
  heading:
    fontFamily: "Amiri, serif"
    fontSize: "22px"
    fontWeight: 700
    lineHeight: 1.3
  title:
    fontFamily: "Readex Pro, sans-serif"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.4
  body:
    fontFamily: "Readex Pro, sans-serif"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: "Readex Pro, sans-serif"
    fontSize: "12px"
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "0.2px"
  caption:
    fontFamily: "Readex Pro, sans-serif"
    fontSize: "11px"
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: "0.3px"
rounded:
  xs: "4px"
  sm: "6px"
  md: "10px"
  lg: "14px"
  xl: "16px"
  sheet: "20px"
spacing:
  gutter: "20px"
  section: "28px"
  section-first: "16px"
  row: "14px"
  row-tight: "12px"
components:
  button-primary:
    backgroundColor: "{colors.rubric-carmine}"
    textColor: "#FFFFFF"
    rounded: "{rounded.md}"
    height: "52px"
    typography: "{typography.label}"
  button-outlined:
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    height: "52px"
    typography: "{typography.label}"
  input-ruled:
    textColor: "{colors.ink}"
    padding: "14px 0"
    typography: "{typography.title}"
  chip-status-stamp:
    textColor: "{colors.stock-low}"
    rounded: "{rounded.xs}"
    padding: "3px 9px"
    typography: "{typography.caption}"
  nav-bottom:
    backgroundColor: "{colors.paper}"
    height: "68px"
    typography: "{typography.caption}"
  heading-rubricated:
    textColor: "{colors.rubric-carmine}"
    typography: "{typography.heading}"
  dialog-modal:
    backgroundColor: "{colors.paper-raised}"
    rounded: "{rounded.xl}"
    padding: "24px"
    typography: "{typography.body}"
---

# Design System: Rukn

## Overview

**Creative North Star: "The Household Ledger on the Calligrapher's Mistara"**

Rukn is a household ledger written on the calligrapher's mistara — the ruled board that keeps lines straight before ink touches paper. Every screen is organized by parallel hairline rules instead of floating cards; structure is drawn, not stacked. The personality is calm and exact, warm the way pressed paper is warm: a tool used a hundred times a month, one-handed, in a supermarket aisle with weak signal. Material 3 governs structure, navigation and components — the world shows through color roles, type, shape and motion, never through off-spec controls.

The palette is a small committed set: cool stone paper ground, iron-gall blue-black text (never pure black), one rubric-carmine accent carrying headings, primary actions and active navigation, gold-leaf hairlines reserved for owner/star moments, and semantic traffic colors used only for stock status. Typography pairs Amiri (Bulaq-press naskh warmth, both scripts) over Readex Pro (bilingual UI, both scripts) — Arabic is first-class, not a translation layer: layouts mirror, numbers localize, charts and codes stay pinned left-to-right.

The world explicitly rejects the inventory category's defaults: the rounded-card dashboard, elevation-as-hierarchy, and font-size sprawl. Hierarchy comes from weight, case, color and rules. The memorable moment is the first-run walkthrough, where an invisible reed pen draws ركن in one continuous stroke and the mistara rules unfurl into the live ledger.

**Key Characteristics:**
- Ruled rows, not cards — 1px hairlines carry all structure, edge to edge
- Rubricated hierarchy — Amiri carmine section headings; weight/case/rule over size
- Stamp-like state marks — squared, outline-first, filled only for the committed OUT state
- Bilingual-first — full RTL mirroring, Arabic-Indic digits, fonts that carry both scripts in one voice
- Flat by default — zero elevation; tonal steps and hairlines do the work of depth
- Authored motion — pen-nib ink reveal, eased page slides, Predictive Back honored

## Colors

The palette reads as one material — paper, ink, one committed rubric accent, a whisper of gold — with semantic traffic colors appearing only on stock stamps.

### Primary
- **Rubric Carmine** (#A32B33): the single committed accent — rubricated section headings, filled primary buttons, active bottom-nav icon/label, focused input rule, the OUT status stamp. Dark mode lifts it to **Rubric Lifted** (#D98A90) for contrast on the ink ground.
- **Stock Out** (#A32B33): OUT aliases the rubric on purpose — "needed now" and "committed accent" are the same urgency.

### Secondary
- **Gold Leaf** (#A97C2F): owner/star moments only — the invite stamp border, owner marks. It never appears as generic chrome.

### Neutral
- **Cool Stone Paper** (#F4F3F0) with **Paper Raised** (#ECEAE4): light ground and raised surfaces (dialogs, sheets, nav bar).
- **Iron-Gall Ink** (#20232B) with **Soft Ink** (#565A66): primary and secondary text on paper.
- **Mistara Rule** (#CFCCC4): every hairline — dividers, input underlines, row separators, the nav's top rule.
- Dark mode inverts the material: **Ink Ground** (#17181C / raised #212228), **Paper Text** (#E8E6E0 / soft #A3A5AF), **Rule Dark** (#3A3B42).
- **Ledger Green** (#2E6B4F) and **Ledger Amber** (#8A6100): IN and LOW stamps only.

### Named Rules
**The Rubric Rule.** Carmine marks what is committed: headings, primary actions, active nav, focus, OUT. If carmine appears on inert chrome, it is a bug.
**The Gold Rule.** Gold appears only on owner/star moments — the invite stamp and owner marks. Never on buttons, links, or navigation.
**The Never-Black Rule.** Grounds and text are paper and iron-gall ink (or their dark-mode pair). Pure #000000 and #FFFFFF never appear as ground or text.

## Typography

**Display Font:** Amiri (Regular/Bold, OFL, `assets/fonts/`)
**Body Font:** Readex Pro (variable, OFL, `assets/fonts/`)
**Both scripts:** each face carries Arabic and Latin — one voice in AR and EN.

**Character:** Bulaq-press naskh warmth for anything that speaks (titles, headings, the brand word) over a precise geometric UI sans for anything that works (rows, labels, numbers). The pairing feels printed rather than rendered.

### Hierarchy
- **Display** (Amiri, w700, 36–57px, 1.15–1.2): the walkthrough brand word and screen-defining moments.
- **Headline** (Amiri, w700/w400, 24–32px, 1.25–1.3): dialog and empty-state titles.
- **Title** (heading: Amiri w700 22px; UI title: Readex w600 16/14px): rubricated section headings in carmine; row titles and link labels.
- **Body** (Readex, w400, 14–16px, 1.5): everything read — row copy, hints, dialogs, walkthrough prose.
- **Label** (Readex, w500–w600, 11–14px, +0.2–0.3px tracking): buttons, nav labels, captions; stamps go w700 with +0.6px tracking, uppercase.

### Named Rules
**The Rule-Over-Size Rule.** Hierarchy is built from weight, case, color and hairline rules — not from inventing font sizes. Screens stay inside this tight scale; a new size needs a new reason.

## Layout

The mistara board is full-bleed: 1px hairlines run edge to edge within a 20px horizontal gutter, and rows — not cards — are the unit of content. Rows carry 12–14px vertical padding (56px minimum tile height); a section opens with 28px above its rubricated heading (16px when it is the first on screen) and 6px between heading and rule.

The masthead is a plain app bar (Amiri title, no elevation, no centering) whose rules do the hierarchy; the space name and currency stamp sit in one ruled row. The bottom navigation is a fixed 68px Material bar with always-visible labels, preceded by the board's bottom hairline. Screens mirror completely in RTL — rows, nav order, chevrons flip automatically (directional icons must never be hand-flipped); charts and invite codes pin left-to-right in both locales. Phone-first compact width is the shipped class; expanded widths step to a Material navigation rail (tablet layout untested).

## Elevation & Depth

There are no shadows in this system except the single FAB (elevation 2): `surfaceTint` is transparent, and app bars, dialogs, sheets and lists all sit at elevation 0. Depth is conveyed by hairlines plus one tonal step (paper → paper-raised; ink ground → ink ground raised) — the way ink sits on a ruled board, not the way cards hover over a feed.

### Named Rules
**The Flat-By-Default Rule.** Surfaces are flat at rest. If something appears to float, it must justify it — only the FAB does.

## Shapes

Marks are squared; surfaces soften with size. Status stamps are near-square (4px), chips 6px, buttons and snackbars 10px, the FAB 14px, dialogs 16px (wearing a hairline border), bottom sheets 20px on top. Borders are always 1px hairlines in the rule color — there are no thick outlines, no gradients, no drop shadows.

### Named Rules
**The Radius-Grows-With-Surface Rule.** The larger the container, the softer its corner; anything pressed as a mark (stamps, chips) stays near-square so state reads like letterpress.

## Components

### Buttons
- **Shape:** gently squared (10px radius), minimum 64×52px — one-hand friendly.
- **Primary:** carmine fill, white label (Readex w600 14px); used for the one committed action per view.
- **Outlined:** hairline border, ink label — secondary actions (Cancel, Join).
- **Text/ghost:** carmine label, no border.
- **States:** Material ink splash (InkSparkle); focus reads through the carmine rule/fill, no glow rings.

### Status Stamps (signature)
Squared outline marks (4px radius, 1px semantic border, transparent fill) carrying an uppercase w700 label with +0.6px tracking — IN green, LOW amber, OUT carmine with a 12%-tint fill reserved for the committed state. Currency badges and priority notes reuse the same mark grammar.

### Rubricated Section Heading (signature)
Amiri w700 22px in carmine, followed immediately by a full-width 1px hairline — the heading is a rubric line on the ruled board, not a font-size jump.

### Inputs / Fields
Ruled underline rows, never boxes: no fill, no side borders; hairline underline at rest, 1.5px carmine when focused; 14px vertical padding; labels and hints in soft ink (Readex). Dialog fields follow the same ruling.

### Hints (signature)
`DismissibleHint` — a full-bleed ruled band under a section heading: body copy plus a 48px close target. Dismissal persists per hint flag; a hint never shows twice.

### Navigation
Material 3 bottom bar, 68px, always-show labels, carmine selected state (icon + label + 14%-tint indicator pill), hairline top border, labels localized per locale. Four destinations: Home, Inventory, Shopping, History.

### Dialogs & Sheets
Dialogs sit on paper-raised with a 16px corner and a 1px hairline border, elevation 0, Amiri headline title. Bottom sheets are paper-raised with a 20px top corner and a drag handle. One primary carmine action per dialog.

### Empty States (signature)
`EmptyLedger` — authored ledger linework illustration, Amiri headline, soft-ink body, one primary action; centered with generous 28px padding so an empty screen still feels composed, not broken.

### FlowChevron
Row-end chevron that inherits `matchTextDirection` — it mirrors itself in RTL. Never hand-flip directional icons.

## Do's and Don'ts

### Do:
- **Do** separate content with full-width 1px hairlines in the rule color — rows and rules are the layout.
- **Do** set section titles in Amiri carmine over their rule; let weight and case do the hierarchy.
- **Do** keep stamps squared and outline-first; fill only the OUT/committed state.
- **Do** mirror the whole layout in RTL, and pin charts, prices and invite codes left-to-right in both locales.
- **Do** format numbers per locale (Arabic-Indic digits under `ar`) and money per Space currency.
- **Do** keep every surface at elevation 0 (FAB excepted) and let one tonal step separate a dialog from the page.

### Don't:
- **Don't** wrap list content in rounded cards or elevated panels — that is the off-world default this design refuses.
- **Don't** introduce new font sizes to create hierarchy; use weight, case, color or a rule instead.
- **Don't** use pure black or pure white as ground or text, and don't add drop shadows to dialogs, sheets or rows.
- **Don't** hand-flip directional icons (chevrons, arrows) — let `matchTextDirection` do it once.
- **Don't** spend carmine on inert chrome or gold on anything but owner/star moments.
- **Don't** ship untranslated labels: every user-facing string lives in the ARB files, EN and AR together.
