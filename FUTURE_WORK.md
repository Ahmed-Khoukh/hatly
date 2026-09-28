# Hatly — Future Work & Architectural Roadmap (`FUTURE_WORK.md`)

*Document Version: 1.0.0*  
*Last Updated: 2026-08-31*

---

## 📋 Table of Contents
1. [Firestore Notification Retention & TTL Policy](#1-firestore-notification-retention--ttl-policy)
2. [Offline-First Enhancements & Cache Management](#2-offline-first-enhancements--cache-management)
3. [Family Analytics & Shopping Intelligence](#3-family-analytics--shopping-intelligence)
4. [Voice Input & AI Assistant Integration](#4-voice-input--ai-assistant-integration)
5. [Internationalization & Multi-Language Expansion](#5-internationalization--multi-language-expansion)

---

## 1. Firestore Notification Retention & TTL Policy

### 🎯 Objective
Prevent unbounded document accumulation in the Firestore `notifications` collection, eliminating unnecessary read operations and ensuring 100% compliance with Firebase Spark (Free Tier) resource quotas.

### 📐 Architecture & Strategy

```mermaid
flowchart LR
    A[List Created / Updated] --> B[NotificationService]
    B --> C[Write Doc with expiresAt = now + 30 days]
    C --> D[(Firestore DB)]
    D --> E[Cloud Firestore TTL Engine]
    E -->|Auto-deletes after 30 days| F[Garbage Collection - Zero Cost]
```

### 🛠 Implementation Specifications

#### A. Document Schema Update
Add an `expiresAt` timestamp field (30 days from creation) to all notification documents in `lib/core/services/notification_service.dart`:

```dart
final now = DateTime.now();
final expiresAt = now.add(const Duration(days: 30));

await docRef.set({
  'id': docRef.id,
  'title': title,
  'body': body,
  'recipient': recipientUidOrSubgroup,
  'recipientName': recipientName,
  'householdId': householdId ?? '',
  'senderUid': senderUid ?? '',
  'type': 'list_updated',
  'createdAt': FieldValue.serverTimestamp(),
  'expiresAt': Timestamp.fromDate(expiresAt), // ⏳ TTL auto-cleanup field
  'isRead': false,
});
```

#### B. Firestore Native TTL Policy Configuration
Enable the built-in Firestore Time-To-Live (TTL) feature:
1. Open the **Firebase Console** ➔ **Firestore Database** ➔ **TTL** tab.
2. Target Collection: `notifications`
3. Timestamp Field: `expiresAt`
4. **Benefit:** Cloud Firestore automatically deletes expired documents in the background at **$0.00 cost** without requiring Cloud Functions or consuming write quotas.

#### C. Sliding Query Retention Window
Bound client-side real-time listener feeds to prevent over-fetching:
```dart
Stream<List<NotificationModel>> watchRecentNotifications(String householdId) {
  final fourteenDaysAgo = DateTime.now().subtract(const Duration(days: 14));
  return firestore
      .collection('notifications')
      .where('householdId', isEqualTo: householdId)
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(fourteenDaysAgo))
      .orderBy('createdAt', descending: true)
      .limit(30)
      .snapshots()
      .map(...);
}
```

---

## 2. Offline-First Enhancements & Cache Management

- **Configured Offline Persistence:** Set explicit cache size bounds in `FirebaseFirestore.instance.settings` (e.g., 100 MB LRU eviction) to ensure optimal app performance on budget devices.
- **Client-Side Image Thumbnail Caching:** Introduce local persistent LRU file caching for decoded Base64 thumbnails to minimize in-memory GC churn on low-RAM devices.

---

## 3. Family Analytics & Shopping Intelligence

- **Monthly Grocery Spending Tracker:** Calculate aggregated household spending trends across completed lists and store categories (Supermarket, Pharmacy, Bakery).
- **Smart Item Suggestions:** Suggest frequently bought items dynamically based on past shopping history and day-of-week purchasing patterns.
- **Duplicate Item Warning:** Alert the list creator if an item is already present in another active household list to prevent accidental duplicate purchases.

---

## 4. Voice Input & AI Assistant Integration

- **Voice List Creation:** Integrate speech-to-text allowing family members to dictate entire grocery lists naturally (e.g., *"Add milk, eggs, and bread to the supermarket list"*).
- **Gemini WhatsApp Audio Parser:** Direct multi-modal transcription of WhatsApp voice notes into structured items using Firebase AI Logic.

---

## 5. Internationalization & Multi-Language Expansion

- **ICU ARB Localization:** Extract hardcoded Arabic / English strings into structured `.arb` localization files supporting French, Spanish, and German locales.
- **RTL / LTR Bi-Directional Layout Verification:** Automated golden widget testing for Arabic RTL layout symmetry.
