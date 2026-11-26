# SupaWash — Freshness, Delivered

A Flutter laundry pickup & delivery mobile app for Kampala, Uganda, built for
**BUC 3130** (Makerere University). The UI implements the full Figma wireframe
set in `docs/screens/` (splash, home, 3-step order flow, tracking, history,
profile, auth) with mock data persisted through `shared_preferences`.

## Features

1. **Authentication (mock)** — sign in / sign up with phone or email, session
   restore across launches, profile name updates, sign out.
2. **Order creation (3 steps)** — pick a service (Wash & Fold, Ironing, Dry
   Cleaning, Bedding), build a cart from the catalog, choose pickup/delivery
   slots and address (with schedule rules: lead time, cut-offs, slot capacity),
   apply the `SAVE15` promo, review pricing, place the order.
3. **Live order tracking** — timeline (Picked up → Washing → Pressing → Out
   for delivery → Delivered) driven by a deterministic demo clock so seeded
   orders progress while you watch; cancel an order before washing starts.
4. **History & profile** — filterable order history with reorder prefill,
   addresses CRUD, notification toggles, account stats.

## Demo account

| Field    | Value                |
| -------- | -------------------- |
| Phone    | `772123456`          |
| Password | `KampalaWash2025`    |

Accounts and orders are seeded on first launch. Passwords are stored in plain
text in `SharedPreferences` — acceptable for a course demo with no real
accounts, **never** do this in production.

## Run it

```bash
flutter pub get
flutter run            # Android/iOS device or emulator
flutter build web      # or: flutter run -d chrome
```

No backend or API keys required; everything runs against local storage.

## Architecture

```
lib/
  main.dart               # boots: warm SharedPreferences -> AuthVM -> runApp
  bootstrap_prefs_*.dart  # platform fallback if the prefs plugin round-trip fails
  app.dart                # MaterialApp + root routes (splash/signIn/signUp/shell)
  models/                 # User, Order, OrderDraft, Address, enums, promo...
  repositories/           # SharedPreferences-backed stores + pricing/schedule rules
  providers/              # ChangeNotifier view models (AuthVM, OrdersVM, ...)
  screens/
    home/home_shell.dart  # bottom nav + NESTED Navigator owning the order flow
    ...                   # one folder per wireframe screen
  theme/ widgets/ utils/
```

Key design decisions:

- **HomeShell owns the session VMs** (`OrdersVM`, `ProfileVM`, `OrderFlowVM`)
  in a `MultiProvider` and hosts the order-flow screens on a **nested
  Navigator inside that scope**. Flow screens must never be pushed on the root
  Navigator: a shell rebuild would otherwise dispose the provider scope under
  mounted routes (the cause of the earlier intermittent
  `Provider<OrderFlowVM> not found` crash).
- **No async gate around the provider subtree.** `main()` resolves the
  SharedPreferences singleton before `runApp`; the repo is adopted one
  microtask later and the VMs tolerate its absence during frame 1, then
  `rebase()` when seeding first writes. This keeps the provider identity
  stable across every rebuild.
- **Deterministic demo clock**: seeded orders derive their live status from
  placement time, so the track screen visibly progresses without a backend.

## Verification

- `flutter analyze` — no issues.
- `flutter test` — 22 unit tests (pricing, schedule rules, repositories).
- Headless-Chrome walkthrough (Playwright) exercising splash → sign-in →
  order flow → tracking → history → profile with zero console errors.
