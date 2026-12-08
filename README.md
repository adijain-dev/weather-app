# Weather App (Flutter)

Flutter weather app built with **Clean Architecture + BLoC**, **Dio**, **GoRouter**, **GetIt**,
the **OpenWeather** API and the **DummyJSON** auth API.

## Features

| Area | What it does |
|---|---|
| Login | `POST /auth/login`, form validation, loading + error states |
| Registration | `POST /users/add`. DummyJSON only *simulates* this (nothing is stored), so the app shows the result honestly, does **not** sign you in, and sends you to Login with an explanation |
| Session | Tokens + profile in secure storage (Android Keystore). On start: `GET /auth/me` -> on 401 `POST /auth/refresh` -> retry. Invalid session = wiped + back to Login. Offline = cached session is kept. Re-validated every time the app returns to the foreground |
| Logout | Confirmation dialog, wipes tokens and cached profile |
| Home | Live weather of your latest search, search box, 5 most recent searches, pull-to-refresh |
| Search results | Separate screen: full weather details, retry on error, pull-to-refresh |
| History | Separate screen: persistent, per user; tap to reopen, remove one, clear all |
| Errors | Invalid city, no internet, timeout, bad API key, rate limit (429), server errors, bad payloads |
| Duplicate requests | 10-minute in-memory cache per city, in-flight duplicates ignored, stale responses dropped |

## Setup

1. Install Flutter (stable, Dart >= 3.10) and an Android SDK / emulator.
2. Get a free key at <https://openweathermap.org/api> (new keys can take up to ~2 hours to activate).
3. Configure the key, **either**
   - copy `.env.example` to `.env` and set `OPENWEATHER_API_KEY=...`, **or**
   - pass it at build time: `--dart-define=OPENWEATHER_API_KEY=...` (takes priority over `.env`).
4. Run:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```
5. Build the APK:
   ```bash
   flutter build apk --release
   # -> build/app/outputs/flutter-apk/app-release.apk
   ```

> The key is compiled into the APK either way (that is true for any client-side key).
> `.env` is git-ignored: never commit it, and rotate the key if it was ever shared.

## Demo login

DummyJSON demo user: `emilys` / `emilyspass` (the login screen has a "Fill DummyJSON demo account" button).
Registered users cannot log in afterwards - that is a DummyJSON limitation, not an app bug.

## Tests

`flutter test` covers: login success/failure/offline, registration (no session created), logout,
session restoration (valid, expired -> refresh, refresh rejected, offline, timeout), weather
search (success, invalid city, duplicate/stale requests), API error mapping (404/401/429/5xx/timeouts),
OpenWeather model parsing, and search-history persistence (per user, remove, clear, restart, corrupt data, limit).

## Manual test checklist (before submitting)

1. Login with a wrong password -> error snackbar. Login with `emilys` -> Home.
2. Kill and reopen the app -> still signed in (Home, no login screen).
3. Search "London" -> Results screen -> back on Home the card shows London; it is in Recent searches.
4. Search "asdfgh" -> "No weather found..." with a Try again button.
5. Turn on airplane mode, search a new city -> "No internet connection"; reopen app -> still signed in.
6. History screen: tap an entry -> opens its weather; remove one; clear all; reopen app -> history persisted.
7. Register -> lands on Login with the DummyJSON notice; registered credentials do not work.
8. Logout -> Login screen; log in as a different DummyJSON user -> their own (empty) history.

See `docs/ARCHITECTURE.md` for the design.
