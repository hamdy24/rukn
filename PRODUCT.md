# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

(Recorded: current shipped target is Android; the FRD scopes Flutter for iOS & Android — iOS is not built yet. Single shared design language across both, not per-OS adaptation.)

## Users

- **Household individuals & partners** (couples/families/flatmates) who cook and shop for a shared home — the FRD's core "individuals and partners" managing one or more Spaces ("Our Home", "Personal", "Parents' House").
- **The shopper in the supermarket aisle**: standing, one-hand on phone, weak cellular reception, checking off the list and recording actual prices paid before leaving the till.
- **Bilingual users**: full Arabic (RTL) and English (LTR) layouts are a non-functional requirement, not a nicety.
  (Users/roles inferred from FRD requirements FR-AUTH/FR-SPC text; no user-research evidence exists.)

## Product Purpose

Household Inventory, Price Tracking & Shared Shopping app (FRD, `D:\0_Projects\Rukn\rukn_home_inventory.pdf`): manage household inventory, a dynamically derived shopping list, historical purchase prices, and real-time collaboration across shared Spaces. Success = two partners planning and executing a shopping trip with zero coordination overhead and zero data loss (including in offline aisles), all on a strictly free-tier backendless backend.

## Positioning

Mechanisms a neighboring app could not trivially copy:

- **Derived shopping list**: the list is not maintained — it is auto-filtered from inventory state (OUT/LOW → shopping), so partners never negotiate "what do we need" over chat.
- **Immutable price history → expected bill**: the estimated basket total and per-item price timelines come from actual checkout records, not estimates.
- **Full-parity collaboration**: owner and editor both have full CRUD — deliberately egalitarian (no read-only sharees), enforced by Postgres RLS isolation between Spaces.
- **Free-tier-only, forever**: no paid compute ever (Supabase Free; no Blaze/Cloud Functions). This is a permanent constraint, not a phase.

## Operating Context

- Home (planning, adding items, reviewing history) → supermarket (aisle-grouped list, 1-tap status toggle, checkout bottom sheet at the till, offline mode) → back home (activity log tells the partner what changed).
- Realtime sync across members' devices; push notifications dispatched from Postgres triggers via pg_net → FCM HTTP v1 (FR-NOT-02, deferred pending Firebase config).
- Backend: Supabase Free Tier (Auth, Postgres+RLS, Realtime), linked to GitHub repo for migrations. Repo will become public.

## Capabilities and Constraints

- FR-AUTH: email/password (Google Sign-In deferred pending OAuth client IDs), profile w/ fcmTokens.
- FR-SPC: multi-Space; owner/editor (full CRUD both); invite code + join; RLS isolation; persisted last-active Space; leave/remove/delete membership actions.
- FR-CAT: 7 seeded default categories per Space; custom category CRUD (name/icon/color), space-scoped.
- FR-INV: 13-attribute item model; realtime sync; 1-tap status toggle (IN/LOW/OUT) and URGENT/ESSENTIAL/OPTIONAL priority.
- FR-SHP: auto-filtered shopping list; group by category (aisles) or sort by priority (URGENT pinned); estimated basket total; checkout bottom sheet (prefilled price/qty, 1-tap confirm, single batched RPC).
- FR-HIS: append-only purchase history; per-item price fluctuations; spending per Space by date range.
- FR-NOT: 4 event templates (added/edited/purchased/joined) with actor+space; per-space mute + URGENT-only filter; in-app chronological Activity Log. FCM push deferred (Firebase config outstanding).
- NFR-01 offline supermarket mode (cache-first reads + JSON mutation queue + replay). NFR-02 bilingual AR/EN RTL, localized numbers, per-space currency EGP/SAR/USD. NFR-03 free-tier quota efficiency (batched checkout, composite indexes).
- Hard constraint: free tier only — no paid compute, ever (D-001).
- Open/undecided product facts: invite-code length discrepancy (FRD extraction reads "4-character", implementation uses 6 — unconfirmed); iOS build timing; whether Google Sign-In ships.

## Brand Commitments

- Name: **Rukn** (repo/app title; Arabic ركن = "corner/nook" — a household corner, plausible identity root, *inferred*, unconfirmed by hamdy).
- Voice/tone, logo, imagery, color commitments: **none established yet** — no brand assets exist in the repo.

## Evidence on Hand

- FRD PDF (source of truth): `D:\0_Projects\Rukn\rukn_home_inventory.pdf`.
- Working code: milestones M0–M7 committed; 36/36 tests; live Supabase (migrations 0001–0009 applied; 0010 pending sync).
- `extras/MANUAL_TEST_CHECKLIST.md` (manual pass script), `DECISIONS.md` (D-001…D-008).
- **Absences future work must not fabricate**: no user research, no analytics, no testimonials, no brand assets, no design system/DESIGN.md, no competitor analysis.

## Product Principles

1. **The list derives itself** — state in, choreography out; never make partners coordinate twice.
2. **The aisle is the stress test** — one hand, weak signal, dark store; if it works there it works everywhere.
3. **Egalitarian by design** — every member can act; isolation is between Spaces, not between partners.
4. **Free-tier honesty** — every read/write is budgeted; batch, index, and cache by default.
5. **Bilingual first-class** — Arabic is not a translation layer; RTL and localized numbers ship together.

## Accessibility & Inclusion

- Required by FRD: native Arabic RTL + English LTR, localized numbers (Arabic-Indic digits), per-space currency.
- No explicit WCAG/contrast/screen-reader standard established in the FRD (open decision — to be defined in the visual-world work).
