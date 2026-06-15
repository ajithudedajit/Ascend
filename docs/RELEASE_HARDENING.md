# Release Hardening Guide

Production builds must be hardened before distribution. The client is treated
as hostile, so these steps raise the cost of reverse engineering, tampering,
and abuse. They complement (never replace) the server-side controls.

## 1. Code obfuscation + symbol stripping

Android:

```sh
flutter build apk --release \
  --obfuscate --split-debug-info=build/symbols \
  --dart-define=FLAVOR=prod -t lib/main_prod.dart
```

iOS:

```sh
flutter build ipa --release \
  --obfuscate --split-debug-info=build/symbols \
  --dart-define=FLAVOR=prod -t lib/main_prod.dart
```

Keep `build/symbols` private; it is required to de-obfuscate crash traces.

## 2. Disable debug functionality in production

- `AppConfig.debugToolsEnabled` is false in prod (see core/config).
- No `debugPrint` of PII; `SecureLogger` is event-only.
- Strip the App Check debug provider from prod entrypoint (`main_prod.dart`
  uses Play Integrity / App Attest, never the debug provider).

## 3. App Check enforcement

Enforce App Check on Firestore, Storage, and all callable functions in the
Firebase console so unattested requests are rejected.

## 4. Certificate pinning

Supply SHA-256 pins via secure build config and wire `CertPinning` into the
Dio client used for downloads. Rotate pins ahead of certificate renewal.

## 5. Secrets & config

- No API keys or secrets committed (see .gitignore).
- `google-services.json` / `GoogleService-Info.plist` injected via CI secrets.
- Environment values passed with `--dart-define`.

## 6. Network

- HTTPS only; cleartext traffic disabled in the Android network security config.
- Reject non-https external links (see LinkActions).

## 7. Abuse mitigation

- Server-side per-user rate limits on privileged callables.
- Deny-by-default Firestore + Storage rules.
- Moderation flag (`isApproved`) gates user-visible documents.
