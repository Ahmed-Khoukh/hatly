# Project Snapshot — Hatly (`snapshot.md`)
*Last Updated: 2026-12-29*

---

## 🟢 Status & Quality Metrics
- **Static Analysis:** `flutter analyze` ➔ **0 errors, 0 warnings**
- **Unit Tests:** `flutter test` ➔ **46/46 passed** across 11 test suites (`app_update_service_test`, `theme_preset_test`, `category_model_test`, `locale_controller_test`, `notification_payload_test`, `router_redirect_test`, `household_model_test`, `shopping_list_model_test`, `user_model_test`, `whatsapp_parser_test`, `image_service_test`).
- **Dark & Light Mode (All 10 Presets):** Every `ThemePreset` includes curated WCAG-AA Dark + Light palettes, persisted via `BrightnessController` (`SharedPreferences`), toggled right above the 10-preset strip in `ThemeSelectorSection`, with adaptive status-bar icons (`AnnotatedRegion<SystemUiOverlayStyle>`) and brightness-aware `AppTheme.*Of(context)` tokens across all screens and widgets.
- **Full English & Arabic Localization (RTL-Safe):** `flutter_localizations` + `gen-l10n` (`lib/l10n/app_en.arb`, `app_ar.arb`), persisted via `LocaleController` (`SharedPreferences`), Settings language toggle, `GoogleFonts.cairo` for Arabic / `GoogleFonts.sora` for English, directional paddings, LTR-locked email/password/invite-code fields, and canonical Firestore keys (`All|All Family` & built-in category IDs) localized purely on display so Arabic shoppers and English admins sync seamlessly.
- **Hardened Security Rules & Indexes (Deployed):** Household membership (`isHouseholdMember`), admin-only household edits (except strict `pendingUserIds` join append), household-scoped `shopping_lists` and `notifications`, and `householdId + createdAt` notification composite index.
- **Pure Reactive Streams:** `userProfileProvider` is 100% read-only; self-healing initialization is cleanly centralized inside `AuthRepository.ensureUserProfile` and called deterministically on auth lifecycle events.
- **Server-Authoritative Ordering:** `ShoppingListRepository.createList` sets `createdAt` and `updatedAt` with `FieldValue.serverTimestamp()`, eliminating client clock skew order corruption.
- **Firestore Concurrency & Offline Sync Safety:** Shopper item status toggles (`updateItemStatus`) use direct offline-safe `FieldPath(['itemStatuses', itemId])` updates (0 ms local cache feedback, `hasPendingWrites` syncing indicator, zero conflict with admin item edits; overlaid cleanly in `ShoppingListModel.fromMap`). Admin list mutations (`addItemToList`, `removeItemFromList`, `updateItemInList`) use atomic `firestore.runTransaction` preventing collaborative overwrite race conditions; household member additions and approvals use atomic `WriteBatch` (`batch.commit()`); token resolution uses parallel `Future.wait` queries; `watchHouseholdMembers` contains empty `whereIn` and 30-item slice guards.
- **Draft Lists, Admin Item Editing & Keyboard Preference:** Unassigned `draft` lists (owner-only Dashboard section, "Save as Draft" on `CreateListScreen`, "Assign & Send" via `reassign_dialog.dart`), reusable `EditItemDialog` (`lib/core/widgets/edit_item_dialog.dart`) for editing name/category/photo in both `CreateListScreen` and `ActiveListScreen`, `keepKeyboardOpenProvider` (`lib/app/config/preferences_controller.dart`) with owner-only Settings toggle, and admin push notifications for both finished lists (`list_completed`) and out-of-stock flags (`item_out_of_stock`).
- **Cloudflare R2 Image Storage & Bulk Multi-Photo Items:** All new single, bulk (up to 15 photos per pick via `pickMultiImage`), and edited item photos upload to Cloudflare R2 (`hatly-images` bucket, 90-day lifecycle auto-expiry) via authenticated `POST /upload` on `hatly-fcm-worker` and serve immutably from `GET /images/<key>` (`ImageService.uploadImage` / `uploadImagesBatch`). Legacy Firestore Base64 `data:image` items remain rendered via `AppImageView`. Photo-only items display localized `Photo #N` labels with larger 72×72 thumbnails on `ActiveListScreen` and full pinch-to-zoom lightbox support.
- **Item Photo Attachments & Glass Zoom Lightbox:** Camera & Gallery photo attachments on item creation (`create_list_screen.dart`), live quick-add photo attachments in `ActiveListScreen`, rounded 40×40dp thumbnail badges on list cards, and full-screen interactive Glass Image Zoom Viewer (`showGlassImageViewerDialog`) supporting pinch-to-zoom and pan across `ActiveListScreen` and `HistoryScreen`.
- **Theme-Adaptive Live Quick-Add Dock:** Bottom sheet in `ActiveListScreen` dynamically adapts to active theme background gradient (`bgGradient.colors.last`) with glass border and drop shadow, eliminating mismatched hardcoded container colors.
- **Luminous Halo Navigation Dock:** True Floating HUD Overlay (`Stack` architecture) with 100% transparent side/bottom gaps and continuous pass-through scrolling (lists scroll completely underneath and past the dock), real-time backdrop blur (`sigma: 25`), dynamic theme surface tint (`theme.backgroundGradient.colors.last`), floating capsule geometry (`borderRadius: 32`), and borderless active tab luminous halo glow (radial ambient light behind icon with icon/text drop shadows).
- **Dynamic Category Icons & Interactive Assignment Chips:** Dashboard active shopping list cards dynamically resolve first-item category store icons/colors, feature merged interactive assignment pills (`[ 👤 Name ▾ ]`) with direct tap-to-reassign modal triggers, and enhanced 0% progress track border affordances.
- **High-Contrast Floating SnackBars:** Global floating SnackBar system (`SnackBarBehavior.floating`, `insetPadding: bottom 90`) using dark `surfaceContainer` with light text for readable contrast and `Colors.red.shade900` for destructive/error alerts.
- **Compact Household Strip & Tap Feedback:** Single-row household header with tap-to-copy invite pill on Dashboard, `Ink`-backed visible tap ripples and theme-locked glow in `GlassCard`, unified reassign pills across Dashboard & Active List, and Material icon badges.
- **Android UX, Edge-to-Edge & Anti-Slop Polish:** Safe-area `bottomSheet` + bottom list clearance and full-row item toggle on `ActiveListScreen`, Android Back-to-Home in `MainShellScreen`, safe Back behavior + `AutofillGroup` keyboard chaining on Auth/Setup, WCAG-AA destructive dialog buttons (`#DC2626`), subgroup delete confirmation, and Reduce Motion support.
- **10-Theme Dynamic Switcher:** 10 curated Glassmorphic themes (`theme_presets.dart`) with instant live preview, `SharedPreferences` persistence (`theme_controller.dart`), and reactive `activeGradientProvider` across all 9 screens.
- **Theme Centralization:** 100% centralized single-file theme architecture via [`AppTheme`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/app/config/theme.dart) + [`ThemePreset`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/app/config/theme_presets.dart).
- **Memory & Lifecycle Safety:** All dialog `TextEditingController` instances bound to `try-finally` or `StatefulWidget` disposal cycles.
- **Code Cleanliness:** 0 dead files, centralized shared components (`reassign_dialog.dart`).
- **Responsive UI & Multi-Device:** Hardened for 320dp small screens, large tablets (max-width card constraints), font scaling (1.5x+), and strict viewport bounds.
- **Accessibility (a11y):** WCAG AA Compliant — 48x48dp touch targets, 4.8:1 input hint contrast, `Semantics` screen reader labels on tabs/checkboxes/pills, full icon tooltips.
- **Live Security Rules:** Deployed to Firebase project `hatly-app-2026` via Firebase MCP.
- **Firebase Infrastructure & Secure Push:** Spark Free Tier (no Cloud Functions). Closed-app FCM HTTP v1 push dispatches route through `cloudflare-worker/` (`https://hatly-fcm-worker.ahmedkhoukh.workers.dev`) using Firebase Auth ID token verification and Cloudflare Worker secrets — zero `.env` or service account keys bundled in the APK.
- **Release Packaging (`v1.4.0+7`):** Application ID & Kotlin package set to `com.ahmedkhoukh.hatly`, registered in Firebase `hatly-app-2026`, with `com.google.gms.google-services` Gradle plugin, R8 keep rules (`android/app/proguard-rules.pro` preserving Firebase Auth session persistence in release builds), zero-dependency in-app GitHub Releases auto-updater (`AppUpdateService` + native `MethodChannel`/`FileProvider` in `MainActivity.kt`, ABI-matched APK download, startup check + Settings card), signed via gitignored `android/key.properties` + `android/app/upload-keystore.jks` (with debug fallback), static adaptive v1 launcher icon across `mipmap-mdpi`..`mipmap-xxxhdpi`, and NovaStream-style `README.md`. Debug builds use `applicationIdSuffix = ".debug"` (`com.ahmedkhoukh.hatly.debug`, label `"Hatly Dev"`, registered in Firebase `hatly-app-2026`) so `flutter run` coexists side-by-side with release APKs. Includes instant Arabic RTL radial glow resolution and Light Mode `/ui-taste` polish (transparent system bars, crisp Light Mode nav pill, neutral idle input icons, elevated neutral Login/Household tabs, calmer Dashboard cards, unclipped card shadows).
- **Future Work & Roadmap:** Comprehensive specifications documented in [`FUTURE_WORK.md`](file:///c:/Users/ahmed/Desktop/flutter/hatly/FUTURE_WORK.md) covering Firestore Notification TTL policies, client query limits, offline persistence, family spending analytics, and voice list creation.
- **Image Strategy & Optimization Guide:** Documented in [`IMAGE_OPTIMIZATION_GUIDE.md`](file:///c:/Users/ahmed/Desktop/flutter/hatly/IMAGE_OPTIMIZATION_GUIDE.md) covering client Base64 tuning, Firestore subcollections, Cloudflare R2, and Cloudinary free tier architectures.

---

## 🏛️ Domain Data Models (`lib/features/*/domain/`)

| Model | File | Fields | Methods |
| :--- | :--- | :--- | :--- |
| **`UserModel`** | [`user_model.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/auth/domain/user_model.dart) | `uid`, `email`, `name`, `householdId`, `fcmToken` | `fromMap()`, `toMap()`, `copyWith()` |
| **`HouseholdModel`** | [`household_model.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/household/domain/household_model.dart) | `id`, `name`, `inviteCode`, `adminId`, `memberIds`, `pendingUserIds`, `subgroups` (`Map<String, List<String>>`), `customCategories` | `fromMap()`, `toMap()`, `activeCategories`, `copyWith()` |
| **`ShoppingListModel`** | [`shopping_list_model.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/domain/shopping_list_model.dart) | `id`, `householdId`, `title`, `createdBy`, `assignedTo`, `assignedToName`, `status` (`draft`/`active`/`completed`), `createdAt`, `updatedAt`, `items`, `hasPendingWrites` | `fromMap()`, `toMap()`, `copyWith()` |
| **`ShoppingItemModel`** | [`shopping_item_model.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/domain/shopping_item_model.dart) | `id`, `name`, `category`, `status` (`pending`/`bought`/`outOfStock`), `note` | `fromMap()`, `toMap()`, `copyWith()` |
| **`CategoryModel`** | [`category_model.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/household/domain/category_model.dart) | `id`, `name`, `colorHex`, `iconName` | `fromMap()`, `toMap()`, `iconData`, `defaultCategories` |

---

## ⚡ Riverpod State Providers & Controllers

| Provider / Controller | Location | Type / Stream | Purpose |
| :--- | :--- | :--- | :--- |
| **`authStateProvider`** | [`auth_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/auth/presentation/auth_controller.dart) | `StreamProvider<User?>` | Listens to Firebase Auth login/logout state. |
| **`userProfileProvider`** | [`auth_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/auth/presentation/auth_controller.dart) | `StreamProvider<UserModel?>` | Streams logged-in user profile document from Firestore. |
| **`authControllerProvider`** | [`auth_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/auth/presentation/auth_controller.dart) | `StateNotifier<AsyncValue<void>>` | Handles `signIn()`, `signUp()`, `signOut()`, `updateProfile()`. |
| **`currentHouseholdProvider`** | [`household_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/household/presentation/household_controller.dart) | `StreamProvider<HouseholdModel?>` | Streams user's active household document in real-time. |
| **`isApprovedMemberProvider`** | [`household_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/household/presentation/household_controller.dart) | `Provider<bool>` | Validates if logged-in user UID is in `household.memberIds`. |
| **`householdMembersProvider`** | [`household_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/household/presentation/household_controller.dart) | `StreamProvider<List<UserModel>>` | Streams all approved family member user profiles. |
| **`pendingMembersProvider`** | [`household_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/household/presentation/household_controller.dart) | `StreamProvider<List<UserModel>>` | Streams pending join requests for admin approval. |
| **`householdControllerProvider`** | [`household_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/household/presentation/household_controller.dart) | `StateNotifier<AsyncValue<void>>` | Actions: `createHousehold()`, `requestJoin()`, `approveJoin()`, `rejectJoin()`, `addSubgroup()`, `updateSubgroups()`, `updateCategories()`. |
| **`activeListsProvider`** | [`shopping_list_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/presentation/shopping_list_controller.dart) | `StreamProvider<List<ShoppingListModel>>` | Streams all active lists in current household. |
| **`draftListsProvider`** | [`shopping_list_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/presentation/shopping_list_controller.dart) | `StreamProvider<List<ShoppingListModel>>` | Streams draft lists for household admin only. |
| **`completedListsProvider`** | [`shopping_list_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/presentation/shopping_list_controller.dart) | `StreamProvider<List<ShoppingListModel>>` | Streams the 30 most recent completed lists in current household. |
| **`singleListProvider`** | [`shopping_list_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/presentation/shopping_list_controller.dart) | `StreamProvider.family<ShoppingListModel?, id>` | Streams a specific shopping list document. |
| **`shoppingListControllerProvider`**| [`shopping_list_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/presentation/shopping_list_controller.dart) | `StateNotifier<AsyncValue<void>>` | Actions: `createList()`, `addItemToList()`, `updateItemInList()`, `updateItemStatus()`, `removeItemFromList()`, `publishDraftList()`, `updateListAssignment()`, `completeList()`, `deleteList()`. |
| **`keepKeyboardOpenProvider`** | [`preferences_controller.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/app/config/preferences_controller.dart) | `StateNotifier<bool>` | Persists whether quick-add inputs keep the keyboard open (admin setting). |
| **`notificationServiceProvider`** | [`notification_service.dart`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/services/notification_service.dart) | `Provider<NotificationService>` | Native notifications, FCM token sync, topic subscriptions, Cloudflare Worker FCM HTTP v1 push dispatches. |

---

## 🎨 UI Design System & Core Widgets (`lib/core/widgets/`)

- **[`GlassCard`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/widgets/glass_card.dart):** Frosted glass container (`enableBlur: false` for 60/120 FPS list performance, `enableBlur: true` for overlays). Supports `fillColor`, `borderColor`, `hasActiveGlow`, `onTap`.
- **[`GlassDialog`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/widgets/glass_dialog.dart):** `showGlassConfirmationDialog()` helper with WCAG AA compliant red button (`#DC2626`) and min 48dp button targets.
- **[`HatlyHeaderBar`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/widgets/hatly_header_bar.dart):** Unified app header bar supporting leading back buttons & trailing actions.
- **[`showReassignListDialog`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/widgets/reassign_dialog.dart):** Shared modal dialog for reassigning shopping lists or publishing drafts (`Assign & Send`) to family members or subgroups.
- **[`showEditItemDialog`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/core/widgets/edit_item_dialog.dart):** Reusable dialog for editing item name, category, and photo (camera/gallery/remove) across `CreateListScreen` and `ActiveListScreen`.
- **[`AppTheme`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/app/config/theme.dart):** Centralized color tokens (`backgroundCanvas`, `surfaceContainer`, `primaryEmerald`, `textPrimary`, `glassFill`, `errorRed`); presets and `ThemeData` managed via [`ThemePreset`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/app/config/theme_presets.dart).

---

## 🗺️ Screen Navigation Matrix (`lib/app/config/`)

- **`/` (Splash Guard):** [`AppSplashScreen`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/app/config/router.dart) — Routes to `/login`, `/household-setup`, or `/dashboard`.
- **`/login`:** [`LoginScreen`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/auth/presentation/login_screen.dart) — Handles login & sign up toggle with `Semantics` tab labels, password visibility tooltip, and tablet max-width constraints.
- **`/household-setup`:** [`HouseholdSetupScreen`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/household/presentation/household_setup_screen.dart) — Create new family group or join with 6-letter invite code, with min 48dp tab hit areas and tablet container constraints.
- **`/dashboard` (Main Shell):** [`MainShellScreen`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/app/config/main_shell_screen.dart) — Bottom nav shell (`IndexedStack`) with `Semantics(selected: ...)` and 48x48dp targets:
  - Index 0: [`DashboardScreen`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/presentation/dashboard_screen.dart)
  - Index 1: [`CreateListScreen`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/presentation/create_list_screen.dart) (Owner only)
  - Index 2: [`HistoryScreen`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/presentation/history_screen.dart)
  - Index 3: [`SettingsScreen`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/settings/presentation/settings_screen.dart)
- **`/shopping-list/:id`:** [`ActiveListScreen`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/presentation/active_list_screen.dart) — Real-time active item checklist, status updates with 48x48dp hit targets, out-of-stock flagging, quick item addition, bounded live progress headers, and list completion.

---

## 🛠️ Key Utilities & Security Constraints

- **[`WhatsAppParser`](file:///c:/Users/ahmed/Desktop/flutter/hatly/lib/features/shopping_list/utils/whatsapp_parser.dart):** `parseRawText(String text)` parses multiline pasted notes / WhatsApp text and autodetects store categories using English/Arabic keyword matching (`_autoDetectCategory`).
- **GPU Scroll Optimization:** Radial background gradients isolated inside `RepaintBoundary` + `Stack` on all list screens.
- **Firestore Offline Mode:** `persistenceEnabled: true` enabled in `main.dart`.
- **Live Security Rules ([`firestore.rules`](file:///c:/Users/ahmed/Desktop/flutter/hatly/firestore.rules)):** Household membership checks (`isHouseholdMember`), strict `pendingUserIds`-only join updates, household-scoped notifications, and 30-day `expiresAt` field on notification docs.
