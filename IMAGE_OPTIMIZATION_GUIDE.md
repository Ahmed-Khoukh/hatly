# Image Strategy & Optimization Guide — Hatly

This document outlines the architectural options, trade-offs, and optimization strategies for handling shopping item photo attachments in the **Hatly** application, maintaining a strict **100% Free / Zero Credit Card** operational budget.

---

## 📌 Executive Summary

| Strategy | Monthly Cost | Max Photos / List | Network Payload | RAM Impact | Implementation Effort |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Current Baseline** (800×800 JPEG Base64 + 250KB guard) | **$0** | ~10–12 items | ~70–120 KB / item | Medium | ✅ Done |
| **Option 1: Optimized Client Base64** (512×512, Q65, ~25KB) | **$0** | **~35–45 items** | **~25–35 KB / item** | Low | ⚡ 5 mins |
| **Option 2: Firestore Subcollections** (`items/{itemId}`) | **$0** | **Unlimited** | ~25–35 KB / item | Low | 🛠️ Medium |
| **Option 3: Cloudflare R2** (10 GB Free, Zero Egress) | **$0** | **Unlimited** | **~15–20 KB / item** | Lowest | 🚀 High |
| **Option 4: Cloudinary Free Tier** (25 GB Bandwidth) | **$0** | **Unlimited** | **~10–15 KB / item** | Lowest | 🚀 Medium |
| **Option 5: Supabase Storage** (1 GB Free S3 Storage) | **$0** | **Unlimited** | ~25–35 KB / item | Lowest | 🚀 Medium |

---

## 🔍 Current Architecture & Constraints

* **Mechanism:** Photos are picked via `image_picker`, read as bytes, Base64 data URL encoded (`data:image/jpeg;base64,...`), and stored directly in the `ShoppingItemModel.imageUrl` field inside the `shopping_lists` document's `items` array.
* **Hard Firestore Constraint:** Cloud Firestore has a hard limit of **1 MB (1,048,576 bytes) per document**.
* **Protective Guard:** `ImageService.maxImageByteSize` enforces a **250 KB** per-image ceiling to guarantee list documents never hit `RESOURCE_EXHAUSTED`.

---

## 🚀 Category 1: Immediate In-Place Client Optimizations (Pure Firestore)

Zero infrastructure changes required; can be applied immediately in Flutter.

### 1. Resolution & Quality Retuning (512×512 @ Quality 65)
* **Rationale:** Grocery item photos are rendered at 40×40dp on list cards and at most ~350–400dp on mobile screens in `showGlassImageViewerDialog`. Capturing at 800×800 produces unnecessary pixel density.
* **Implementation:**
  In `lib/features/shopping_list/presentation/active_list_screen.dart` and `create_list_screen.dart`:
  ```dart
  final picked = await picker.pickImage(
    source: source,
    maxWidth: 512,
    maxHeight: 512,
    imageQuality: 65,
  );
  ```
* **Impact:** Average image size drops from ~90 KB down to **~22–30 KB Base64**. A single shopping list can hold **35+ item photos** before reaching 1MB.

---

### 2. Dual-Layer Thumbnail & Full Image Split
* **The Problem:** When opening an active shopping list with 20 items, downloading 20 full Base64 photos inflates the initial snapshot transfer.
* **The Solution:**
  * Store a micro thumbnail (`thumbnailUrl`): 80×80 @ Quality 50 (~2–4 KB Base64).
  * Store full detail (`fullImageUrl`): 512×512 @ Quality 65 (~25 KB Base64).
  * Only render the micro thumbnail in the list scroll view, and load the full detail image when tapped.

---

### 3. Flutter `ImageCache` Decode Bounds (`cacheWidth` / `cacheHeight`)
* **The Problem:** Decoding multiple Base64 images directly into unconstrained memory bitmaps can cause UI micro-stutters during fast scrolling.
* **The Solution:** In `lib/core/widgets/app_image_view.dart`, instruct Flutter to resize during image decoding:
  ```dart
  Image.memory(
    bytes,
    cacheWidth: 120,
    cacheHeight: 120,
    fit: fit ?? BoxFit.cover,
  );
  ```

---

## 🗄️ Category 2: Structural Database Optimization (Subcollections)

### Migrate from Document Array to Subcollection: `shopping_lists/{listId}/items/{itemId}`

```
/shopping_lists/{listId}
  ├── title: "Weekly Groceries"
  ├── status: "active"
  ├── householdId: "..."
  └── /items/{itemId}
        ├── name: "Almarai Milk 2L"
        ├── category: "Supermarket"
        ├── status: "pending"
        └── imageUrl: "data:image/jpeg;base64,..." (Up to 1MB each!)
```

### Advantages:
1. **Independent 1MB Limit:** Every single item document has its own 1MB quota. A list can contain **hundreds of photo items** without risking document overflow.
2. **Atomic Row Updates:** Marking an item as `bought` only mutates that specific item document, eliminating array-rewrite transactions (`runTransaction`) and lost-update collisions.

### Trade-Offs:
* **Read Consumption:** Querying a list of 20 items costs 20 Firestore document reads instead of 1. On Firebase Spark Free Tier (50,000 reads/day), this is viable for small families but requires monitoring.

---

## ☁️ Category 3: Free Cloud Object Storage Solutions (Ditching Base64)

Completely decouples images from Firestore, storing clean ~50-byte URLs in document fields.

### 🥇 1. Cloudflare R2 (Recommended Cloud Architecture)
* **Free Tier Allocation:** **10 GB storage / month** permanently free.
* **Zero Egress Fees:** **$0.00 bandwidth charges**, no matter how many times family members view photos.
* **Integration Strategy:**
  1. Create a free Cloudflare account and create an R2 bucket (`hatly-photos`).
  2. Deploy a lightweight, free Cloudflare Worker (or S3 pre-signed upload URL).
  3. App uploads image directly to R2 via HTTP PUT.
  4. Save public CDN URL in Firestore (`https://pub-xxx.r2.dev/items/item_123.jpg`).

---

### 🥈 2. Cloudinary Free Tier (Auto-Optimization & CDN)
* **Free Tier Allocation:** 25 Monthly Credits (~25 GB storage or bandwidth).
* **Killer Feature:** Dynamic, on-the-fly image transformations via URL:
  ```
  https://res.cloudinary.com/hatly/image/upload/w_400,c_scale,f_auto,q_auto/item_123.jpg
  ```
  Automatically serves AVIF/WebP based on device capabilities and downsamples on the edge.
* **Integration Strategy:** Supports direct unsigned uploads from Flutter using HTTP multipart requests without server-side tokens.

---

### 🥉 3. Supabase Storage (Dedicated Free S3 Bucket)
* **Free Tier Allocation:** **1 GB free storage** on the free tier with **zero credit card required**.
* **Integration Strategy:**
  1. Create a free Supabase project solely for its Storage bucket.
  2. Use the official `supabase_flutter` SDK or direct REST API:
     ```dart
     await supabase.storage.from('item-photos').upload('path/item.jpg', file);
     final url = supabase.storage.from('item-photos').getPublicUrl('path/item.jpg');
     ```
  3. Store the public URL in Firestore.

---

## 🗺️ Recommended Phased Implementation Roadmap

### Phase 1: Immediate Tuning (Today)
- [ ] Retune `maxWidth: 512, maxHeight: 512, imageQuality: 65` in `active_list_screen.dart` and `create_list_screen.dart`.
- [ ] Add `cacheWidth: 120, cacheHeight: 120` to `AppImageView` for thumbnail rendering.
- [ ] Benefit: Instantly triples photo capacity per list with 0 risk.

### Phase 2: Structural Safety (Medium Term)
- [ ] Migrate `items` to a Firestore subcollection (`shopping_lists/{listId}/items`) if household lists frequently exceed 30 items with photos.

### Phase 3: Cloud Decoupling (Long Term / Production)
- [ ] Provision **Cloudflare R2** with a free public worker for S3-compatible, zero-cost cloud storage.
