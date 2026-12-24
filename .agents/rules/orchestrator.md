# Hatly Master AI Orchestrator Guidelines

This document serves as the **Master Orchestrator Guide** for Antigravity AI agents working on the **Hatly** codebase (Android-only Flutter, Riverpod, Firebase Spark Free Tier, Glassmorphic UI, EN/AR RTL).

---

## 🎯 1. Master Skill Dispatcher Matrix

Whenever the user requests a task, consult this matrix and load the matching skill by **name** (do not hardcode plugin paths — Antigravity resolves enabled plugin skills automatically).

| Task Category | Trigger / Condition | Skill Name(s) |
| :--- | :--- | :--- |
| **New Feature & Spec Design** | Designing or scaffolding a complex new feature | `brainstorming` |
| **Architecture & Layering** | Structuring features into UI, Controller, Domain, Data | `flutter-apply-architecture-best-practices` |
| **State Management** | Riverpod providers, streams, `StateNotifier`, disposal | `riverpod` |
| **UI Layouts & Responsiveness** | Adaptive screens, fixing overflow/unbounded errors | `flutter-build-responsive-layout`, `flutter-fix-layout-issues` |
| **UI Polish & Critique** | Android UI/UX audits, anti-slop review, visual craft | `ui-taste` |
| **Localization (EN / AR RTL)** | Adding/updating strings, RTL layout, ARB generation | `flutter-setup-localization` |
| **Data Models & Serialization** | Writing or updating `fromMap`, `toMap`, `copyWith` | `flutter-implement-json-serialization` |
| **Modern Dart Idioms** | Constructor refactoring, pattern matching, switch expressions | `dart-use-primary-constructors`, `dart-use-pattern-matching` |
| **Routing & Navigation** | GoRouter paths, redirects, shell routes | `flutter-setup-declarative-routing` |
| **Firestore & Security Rules** | Queries, transactions, indexes, `firestore.rules` | `firebase-cloud-firestore` |
| **Push & Real-time Notifications** | FCM HTTP v1 via Cloudflare Worker, local notifications | `notification-system-maker` |
| **Runtime Errors & Debugging** | Runtime crashes, exceptions, package conflicts | `dart-fix-runtime-errors`, `dart-resolve-package-conflicts` |
| **Unit & Widget Testing** | Tests for models, controllers, or UI widgets | `dart-add-unit-test`, `flutter-add-widget-test` |
| **Code Review & Audits** | Change reviews, bloat/bug/security checks | `ponytail-review`, `ultimate-code-reviewer` *(when `git-and-review` plugin is enabled)* |
| **Codebase Snapshot & Blueprint** | Refreshing token-efficient project snapshot | `snapshot-maker` |
| **Static Verification** | Linter checks & mechanical auto-fixes | `dart-run-static-analysis` |

---

## 🛠️ 2. Execution Workflow Protocol

Whenever executing edits on **Hatly**, follow this **6-stage protocol**:

```mermaid
flowchart TD
    A[User Request] --> B[1. Consult Snapshot & Skill Matrix]
    B --> C[2. Inspect Source Files]
    C --> D[3. Implement Modular Changes]
    D --> E[4. Run Static Verification: flutter analyze]
    E --> F{Issues Found?}
    F -- Yes --> D
    F -- No --> G[5. Report Summary & Verification Output]
    G --> H[6. Update snapshot.md]
```

### Stage 1: Context & Skill Selection
- Consult [`snapshot.md`](file:///c:/Users/ahmed/Desktop/flutter/hatly/snapshot.md) first to minimize unnecessary reads.
- Identify the relevant skill(s) from the matrix above and read their `SKILL.md` when the task involves complex steps.

### Stage 2: Codebase Inspection
- Never guess code logic, paths, or class properties.
- Read existing files and search call sites across `lib/features/` and `lib/core/` before editing.

### Stage 3: Modular Implementation
- Keep components decoupled:
  - `data/`: Repositories handling Firestore & Auth.
  - `domain/`: Pure Dart Data Models (`UserModel`, `HouseholdModel`, `ShoppingListModel`, `ShoppingItemModel`, `CategoryModel`).
  - `presentation/`: Riverpod `ConsumerStatefulWidget` / `ConsumerWidget` + `StateNotifier` controllers.
- Reuse core widgets:
  - Header: [`HatlyHeaderBar`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/widgets/hatly_header_bar.dart)
  - Cards: [`GlassCard`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/widgets/glass_card.dart)
  - Dialogs: [`showGlassConfirmationDialog`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/widgets/glass_dialog.dart)
  - Reassignment: [`showReassignListDialog`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/widgets/reassign_dialog.dart)

### Stage 4: Static Verification
- Run `flutter analyze` after any code edits — ensure **0 errors, 0 warnings, 0 unused imports**.
- Run `flutter test` when modifying logic, models, controllers, localization, or routing.

### Stage 5: Verification & Walkthrough
- Provide a concise summary of edits made and exact verification output.

### Stage 6: Maintain Token-Efficient Project Snapshot
- After completing and verifying code edits, update [`snapshot.md`](file:///c:/Users/ahmed/Desktop/flutter/hatly/snapshot.md) at the project root so project state, providers, and component changes stay synchronized.

---

## 🎨 3. Hatly Architecture & Design System Standard

- **Platform Scope:** **Android-only** — skip iOS-specific audits and platform work.
- **Packaging & Firebase IDs:**
  - Release / Profile: `com.ahmedkhoukh.hatly` (label `"Hatly"`), signed via gitignored `android/key.properties` + `android/app/upload-keystore.jks`.
  - Debug: `com.ahmedkhoukh.hatly.debug` (`applicationIdSuffix = ".debug"`, label `"Hatly Dev"`), registered separately in Firebase `hatly-app-2026` and selected via `kDebugMode` in `lib/firebase_options.dart`.
- **Theme & Colors (10 Presets × Dark & Light Mode):**
  - Presets live in [`theme_presets.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/app/config/theme_presets.dart); brightness persists via `BrightnessController` (`SharedPreferences`, default Dark).
  - Always use brightness-aware tokens (`AppTheme.*Of(context)` and `Theme.of(context).colorScheme.*`) instead of hardcoded dark/light colors.
- **Localization & Typography (EN / AR RTL):**
  - English uses `GoogleFonts.sora`; Arabic (RTL) uses `GoogleFonts.cairo`.
  - For every new user-facing UI string, add keys to **both** `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, then run `flutter gen-l10n`.
  - Use directional layout APIs (`EdgeInsetsDirectional`, `AlignmentDirectional`); keep email/password/invite-code inputs LTR.
  - Store canonical language-neutral keys in Firestore (`assignedTo: 'All'`, built-in category IDs) and localize only on display.
- **Firebase Infrastructure & Push Security:**
  - **Spark Free Tier Only:** No Firebase Cloud Functions.
  - **No Secrets in Git or APKs:** Never re-introduce `.env`, `flutter_dotenv`, `googleapis_auth`, `android/key.properties`, or `*.jks` into Git or bundled Flutter assets.
  - Closed-app FCM HTTP v1 push dispatches route through **`cloudflare-worker/`** (`https://hatly-fcm-worker.ahmedkhoukh.workers.dev`), authenticating callers with Firebase Auth ID tokens and keeping service-account credentials in Cloudflare Worker secrets.
- **State Management:**
  - `flutter_riverpod` streams and `StateNotifier` controllers. Always cancel subscriptions and dispose controllers cleanly.
- **Release Discipline:**
  - Never commit, push, or publish a GitHub Release without user approval.
  - Always verify no `.env` or secret files exist in built APKs, and pass UTF-8 `--notes-file` to `gh release create/edit` on Windows.
