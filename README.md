# Rukn (ركن)

A multi-user Flutter mobile app for household inventory, price tracking, and shared shopping — built for couples/families managing home supplies together in real time.

## What it does

- **Spaces** — independent shared workspaces ("Our Home", "Personal", …) with owner/editor roles and 6-character invite codes.
- **Inventory** — every item tracks stock status (in / low / out), priority (urgent / essential / optional), remaining quantity, needed quantity, and last purchase price/quantity/date.
- **Shopping list** — auto-generated from out-of-stock and low-stock items, groupable by category (supermarket aisles) or priority, with an estimated basket total before checkout.
- **Checkout** — one-tap confirm via bottom sheet that updates stock, records the price paid, and appends an immutable purchase-history entry.
- **Price history** — per-item price trends and spending per space, filtered by date range or category.
- **Real-time sync & push** — all changes propagate live to members; events (item added/purchased, member joined) trigger push notifications with per-space mute and priority filters.
- **Offline supermarket mode** — browse, check off, and edit prices offline; syncs when connectivity returns.
- **Bilingual** — full Arabic (RTL) and English (LTR) support with configurable space currency (EGP / SAR / USD).

## Architecture

| Layer | Choice |
|---|---|
| Client | Flutter (iOS & Android) |
| State / DI | Riverpod, feature-first structure under `lib/features/` |
| Navigation | go_router |
| Backend | Supabase Free Tier — Auth, Postgres + Row-Level Security, Realtime |
| Push | FCM HTTP v1, dispatched from Postgres triggers via `pg_net` (no paid compute) |

Strict constraint: 100% free-tier backendless operation — no paid servers, no paid cloud functions.

## Getting started

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Requires Flutter 3.44+ . Supabase credentials are supplied via environment/local config — never committed (see `.gitignore`).

Android builds additionally need `android/app/google-services.json` from FlutterFire. It is never committed either, so a fresh clone must add it (or run `flutterfire configure`) before `flutter build apk` or `flutter run` on Android.

`lib/firebase_options.dart` is gitignored for the same reason: it carries Firebase API keys. A fresh clone must regenerate it with `flutterfire configure` before `flutter analyze`, `flutter test` or any build, because `lib/main.dart` imports it. Never commit it back.

## Project layout

```
lib/
  core/                 # theme, routing, l10n, Supabase client, utils
  features/
    auth/               # sign-up/in, profile
    spaces/             # workspaces, invites, membership
    categories/         # master data
    inventory/          # items, stock status
    shopping/           # auto-filtered list, checkout
    history/            # purchase history, price analytics
    notifications/      # push tokens, activity log
```
