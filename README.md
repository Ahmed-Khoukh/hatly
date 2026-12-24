<div align="center">

<img src="assets/images/hatly_icon.png" alt="Hatly Icon" width="140" />

# Hatly

**Real-time family shopping list Android app built with Flutter, Riverpod, Firebase, and glassmorphic UI.**

[![Version](https://img.shields.io/badge/version-1.2.0-10B981?style=flat-square)](https://github.com/Ahmed-Khoukh/hatly/releases)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/platform-Android-081425?style=flat-square)](#download--install)

</div>

---

## Features

- **Real-Time Household Sync** — Shared shopping lists backed by Cloud Firestore streams with offline persistence, instant item check-offs, and automatic `updatedAt` server timestamps.
- **Role-Based Family Management** — Create or join a household with approval gating, organize members into custom subgroups (e.g., *Parents*, *Kids*), and assign or reassign lists to individuals, subgroups, or the whole family.
- **Smart List Creation & Paste Import** — Paste multi-line messages from WhatsApp or Notes to split items cleanly, attach compressed item photos (with a 250 KB ceiling and cached Base64 rendering), and add notes per item.
- **Targeted Push Notifications** — Closed-app FCM HTTP v1 pushes dispatched through a secure Cloudflare Worker (zero secrets bundled inside the APK) with sender exclusion, high-importance Android channel, and 30-day Firestore TTL expiry metadata.
- **History & Quick Re-Order** — Browse the latest 30 completed shopping lists and re-order any past list in one tap (with stale item notes automatically cleared).
- **Full English & Arabic (RTL) Support** — In-app language switcher in Settings, Cairo Arabic typography, directional layouts, canonical Firestore keys (so English admins and Arabic shoppers stay in sync seamlessly), and a localized 5-second Undo SnackBar when removing items.
- **Glassmorphic UI & 10 Dark/Light Theme Presets** — Switch between Dark and Light mode across all 10 accent themes (persisted locally), with RTL-aware radial glow, adaptive status-bar icons, Android Back-to-Home navigation, press ripples, Reduce Motion support, and accessible contrast.

---

## Download & Install

Grab the APK matching your device architecture from the [Releases](https://github.com/Ahmed-Khoukh/hatly/releases) page:

| APK File | Best For |
| :--- | :--- |
| `app-arm64-v8a-release.apk` | Most modern 64-bit Android phones (recommended) |
| `app-armeabi-v7a-release.apk` | Older 32-bit Android phones |
| `app-x86_64-release.apk` | Android emulators & x86_64 devices |

> **Application ID:** `com.ahmedkhoukh.hatly`

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| Framework | Flutter 3.x / Dart 3.12+ |
| State Management | `flutter_riverpod` |
| Navigation | `go_router` (reactive redirect guard) |
| Backend & Auth | Firebase Auth + Cloud Firestore (Spark Free Tier) |
| Push Notifications | `firebase_messaging` + `flutter_local_notifications` + Cloudflare Worker (FCM HTTP v1) |
| Local Storage | `shared_preferences` (theme persistence) |
| Media | `image_picker` (compressed local Base64 storage) |

---

## Build From Source

```bash
git clone https://github.com/Ahmed-Khoukh/hatly.git
cd hatly
flutter pub get
flutter analyze
flutter test
```

### Build Split-per-ABI Release APKs

```bash
flutter build apk --release --split-per-abi
```

Output APKs are written to `build/app/outputs/flutter-apk/`.

> **Release Signing:** If `android/key.properties` is absent, release builds automatically fall back to debug signing so anyone can clone and build immediately. To sign with your own keystore, create `android/key.properties` pointing to your `.jks` file (gitignored).

### Push Notification Worker Setup

Closed-app FCM HTTP v1 push notifications are dispatched through `cloudflare-worker/` so no service account key is ever bundled inside the APK:

```bash
cd cloudflare-worker
npx wrangler login
npx wrangler deploy
npx wrangler secret put FCM_CLIENT_EMAIL
npx wrangler secret put FCM_PRIVATE_KEY
```

See [`.env.example`](.env.example) for the required secret names and optional `--dart-define=FCM_WORKER_URL=...` override.

---

<div align="center">
Made by <strong>Ahmed Khoukh</strong>
</div>
