import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/shopping_item_model.dart';
import '../domain/shopping_list_model.dart';

class ShoppingListRepository {
  final FirebaseFirestore firestore;

  ShoppingListRepository({required this.firestore});

  /// Create a new shopping list document in Firestore.
  /// Enforces server-authoritative timestamps to prevent client clock skew ordering bugs.
  Future<void> createList(ShoppingListModel list) async {
    final docRef = firestore.collection('shopping_lists').doc();
    final listWithId = list.copyWith(id: docRef.id);
    final data = listWithId.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    await docRef.set(data);
  }

  /// Watch active shopping lists for a specific household in real-time.
  Stream<List<ShoppingListModel>> watchActiveHouseholdLists(String householdId) {
    return firestore
        .collection('shopping_lists')
        .where('householdId', isEqualTo: householdId)
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => ShoppingListModel.fromMap(
              doc.data(),
              doc.id,
              hasPendingWrites: doc.metadata.hasPendingWrites,
            ),
          )
          .toList();
    });
  }

  /// Watch draft shopping lists for a specific household in real-time (admin-only).
  Stream<List<ShoppingListModel>> watchDraftHouseholdLists(String householdId) {
    return firestore
        .collection('shopping_lists')
        .where('householdId', isEqualTo: householdId)
        .where('status', isEqualTo: 'draft')
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => ShoppingListModel.fromMap(
              doc.data(),
              doc.id,
              hasPendingWrites: doc.metadata.hasPendingWrites,
            ),
          )
          .toList();
    });
  }

  /// Watch completed/archived shopping lists for a specific household (capped at 30 most recent).
  Stream<List<ShoppingListModel>> watchCompletedHouseholdLists(String householdId) {
    return firestore
        .collection('shopping_lists')
        .where('householdId', isEqualTo: householdId)
        .where('status', isEqualTo: 'completed')
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ShoppingListModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// Watch an individual shopping list document in real-time.
  Stream<ShoppingListModel?> watchList(String listId) {
    return firestore
        .collection('shopping_lists')
        .doc(listId)
        .snapshots(includeMetadataChanges: true)
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return ShoppingListModel.fromMap(
          doc.data()!,
          doc.id,
          hasPendingWrites: doc.metadata.hasPendingWrites,
        );
      }
      return null;
    });
  }

  /// Offline-safe update of an item's status and optional note using per-item FieldPath.
  /// Writes to local cache immediately and never conflicts with concurrent admin item edits.
  Future<void> updateItemStatus({
    required String listId,
    required String itemId,
    required String status,
    String? note,
  }) async {
    final trimmedNote = note?.trim();
    final statusPayload = <String, dynamic>{
      'status': status,
      if (status == 'outOfStock' && trimmedNote != null && trimmedNote.isNotEmpty)
        'note': trimmedNote,
    };
    await firestore.collection('shopping_lists').doc(listId).update({
      FieldPath(['itemStatuses', itemId]): statusPayload,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Admin-only edit of an item's name, category, and photo inside an atomic transaction.
  /// Leaves itemStatuses untouched so offline shopper toggles are preserved.
  Future<void> updateItemInList({
    required String listId,
    required ShoppingItemModel updatedItem,
  }) async {
    final docRef = firestore.collection('shopping_lists').doc(listId);
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists || snapshot.data() == null) return;

      final rawItems = snapshot.data()!['items'] as List? ?? [];
      final updatedItems = rawItems.map((e) {
        final existing =
            ShoppingItemModel.fromMap(Map<String, dynamic>.from(e as Map));
        if (existing.id == updatedItem.id) {
          return existing.copyWith(
            name: updatedItem.name,
            category: updatedItem.category,
            imageUrl: updatedItem.imageUrl,
            clearImageUrl: updatedItem.imageUrl == null,
          );
        }
        return existing;
      }).toList();

      transaction.update(docRef, {
        'items': updatedItems.map((i) => i.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Publish a draft list as active and assign it to a recipient or subgroup.
  Future<void> publishDraftList({
    required String listId,
    required String assignedTo,
    required String assignedToName,
  }) async {
    await firestore.collection('shopping_lists').doc(listId).update({
      'status': 'active',
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Add a new item to an active shopping list atomically using transaction.
  Future<void> addItemToList({
    required String listId,
    required ShoppingItemModel item,
  }) {
    return addItemsToList(listId: listId, items: [item]);
  }

  /// Append multiple items to a shopping list in one atomic transaction.
  /// Leaves itemStatuses untouched so offline shopper toggles are preserved.
  Future<void> addItemsToList({
    required String listId,
    required List<ShoppingItemModel> items,
  }) async {
    if (items.isEmpty) return;
    final docRef = firestore.collection('shopping_lists').doc(listId);
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists || snapshot.data() == null) return;

      final list = ShoppingListModel.fromMap(snapshot.data()!, snapshot.id);
      final existingIds = list.items.map((i) => i.id).toSet();
      final toAdd = items.where((i) => existingIds.add(i.id)).toList();
      if (toAdd.isEmpty) return;
      final updatedItems = List<ShoppingItemModel>.from(list.items)..addAll(toAdd);

      transaction.update(docRef, {
        'items': updatedItems.map((i) => i.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Remove an item from an active shopping list atomically using transaction.
  Future<void> removeItemFromList({
    required String listId,
    required String itemId,
  }) async {
    final docRef = firestore.collection('shopping_lists').doc(listId);
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists || snapshot.data() == null) return;

      final list = ShoppingListModel.fromMap(snapshot.data()!, snapshot.id);
      final updatedItems = list.items.where((i) => i.id != itemId).toList();

      transaction.update(docRef, {
        'items': updatedItems.map((i) => i.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Mark list as completed
  Future<void> completeList(String listId) async {
    await firestore.collection('shopping_lists').doc(listId).update({
      'status': 'completed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete a shopping list document from Firestore.
  Future<void> deleteList(String listId) async {
    await firestore.collection('shopping_lists').doc(listId).delete();
  }

  /// Reassign a shopping list to a new recipient or subgroup in real-time.
  Future<void> updateListAssignment({
    required String listId,
    required String assignedTo,
    required String assignedToName,
  }) async {
    await firestore.collection('shopping_lists').doc(listId).update({
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
