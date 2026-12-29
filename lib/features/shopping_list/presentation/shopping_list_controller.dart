import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/firebase_providers.dart';
import '../../../core/services/image_service.dart';
import '../../../core/services/notification_service.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../household/presentation/household_controller.dart';
import '../data/shopping_list_repository.dart';
import '../domain/shopping_item_model.dart';
import '../domain/shopping_list_model.dart';

/// Provider for [ShoppingListRepository].
final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  return ShoppingListRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

/// StreamProvider fetching all active lists in the active household.
final activeListsProvider = StreamProvider<List<ShoppingListModel>>((ref) async* {
  final authUser = ref.watch(authStateProvider).value;
  final household = ref.watch(currentHouseholdProvider).value;

  if (authUser == null || household == null) {
    yield [];
    return;
  }

  try {
    await for (final lists in ref
        .watch(shoppingListRepositoryProvider)
        .watchActiveHouseholdLists(household.id)) {
      if (ref.read(authStateProvider).value == null) {
        yield [];
        return;
      }
      yield lists;
    }
  } catch (e) {
    yield [];
  }
});

/// StreamProvider fetching draft lists in the active household (admin-only).
final draftListsProvider = StreamProvider<List<ShoppingListModel>>((ref) async* {
  final authUser = ref.watch(authStateProvider).value;
  final household = ref.watch(currentHouseholdProvider).value;

  if (authUser == null ||
      household == null ||
      authUser.uid != household.adminId) {
    yield [];
    return;
  }

  try {
    await for (final lists in ref
        .watch(shoppingListRepositoryProvider)
        .watchDraftHouseholdLists(household.id)) {
      if (ref.read(authStateProvider).value == null) {
        yield [];
        return;
      }
      yield lists;
    }
  } catch (e) {
    yield [];
  }
});

/// StreamProvider fetching the 30 most recent completed lists in the active household.
final completedListsProvider = StreamProvider<List<ShoppingListModel>>((ref) async* {
  final authUser = ref.watch(authStateProvider).value;
  final household = ref.watch(currentHouseholdProvider).value;

  if (authUser == null || household == null) {
    yield [];
    return;
  }

  try {
    await for (final lists in ref
        .watch(shoppingListRepositoryProvider)
        .watchCompletedHouseholdLists(household.id)) {
      if (ref.read(authStateProvider).value == null) {
        yield [];
        return;
      }
      yield lists;
    }
  } catch (e) {
    yield [];
  }
});

/// StreamProvider watching a single shopping list document in real-time.
final singleListProvider =
    StreamProvider.family<ShoppingListModel?, String>((ref, listId) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) {
    return Stream.value(null);
  }

  return ref.watch(shoppingListRepositoryProvider).watchList(listId);
});

/// StateNotifier for list creation, item status toggling, and notification dispatch.
class ShoppingListController extends StateNotifier<AsyncValue<void>> {
  final ShoppingListRepository repository;
  final Ref ref;

  ShoppingListController({
    required this.repository,
    required this.ref,
  }) : super(const AsyncValue.data(null));

  /// Create a new shopping list (or save as an unassigned draft) with optional attached item images
  Future<void> createList({
    required String title,
    required String assignedTo,
    required String assignedToName,
    required List<ShoppingItemModel> items,
    Map<String, File>? itemImageFiles,
    bool isDraft = false,
  }) async {
    final user = ref.read(authStateProvider).value;
    final household = ref.read(currentHouseholdProvider).value;

    if (user == null || household == null) return;

    state = const AsyncValue.loading();

    final updatedItems = <ShoppingItemModel>[];
    final imageService = ref.read(imageServiceProvider);

    // Upload all attached item photos in bounded parallel batches to R2
    final itemsWithFiles = <ShoppingItemModel>[];
    final filesToUpload = <File>[];
    if (itemImageFiles != null) {
      for (final item in items) {
        final file = itemImageFiles[item.id];
        if (file != null) {
          itemsWithFiles.add(item);
          filesToUpload.add(file);
        }
      }
    }

    final uploadedUrls = filesToUpload.isEmpty
        ? const <String?>[]
        : await imageService.uploadImagesBatch(filesToUpload);
    final uploadedByItemId = <String, String?>{};
    var failedUploads = 0;
    for (var i = 0; i < itemsWithFiles.length; i++) {
      final url = uploadedUrls[i];
      if (url == null) failedUploads++;
      uploadedByItemId[itemsWithFiles[i].id] = url;
    }

    if (failedUploads > 0) {
      state = AsyncValue.error(
        Exception(
          'Failed to upload $failedUploads photo(s). Check your connection.',
        ),
        StackTrace.current,
      );
      return;
    }

    for (final item in items) {
      if (uploadedByItemId.containsKey(item.id)) {
        updatedItems.add(item.copyWith(imageUrl: uploadedByItemId[item.id]));
      } else {
        updatedItems.add(item);
      }
    }

    final newList = ShoppingListModel(
      id: '',
      householdId: household.id,
      title: title.trim(),
      createdBy: user.uid,
      assignedTo: isDraft ? '' : assignedTo,
      assignedToName: isDraft ? '' : assignedToName,
      status: isDraft ? 'draft' : 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      items: updatedItems,
    );

    final result =
        await AsyncValue.guard(() => repository.createList(newList));
    state = result;

    if (!result.hasError && !isDraft) {
      ref.read(notificationServiceProvider).sendListCreatedNotification(
            listTitle: title.trim(),
            recipientUidOrSubgroup: assignedTo,
            recipientName: assignedToName,
            householdId: household.id,
            senderUid: user.uid,
          );
    }
  }

  /// Offline-safe update of item status (pending, bought, outOfStock).
  /// Intentionally skips setting global loading state so quick toggles never block UI.
  Future<void> updateItemStatus({
    required String listId,
    required String itemId,
    required String status,
    String? note,
    String? listTitle,
    String? itemName,
  }) async {
    try {
      await repository.updateItemStatus(
        listId: listId,
        itemId: itemId,
        status: status,
        note: note,
      );
      if (status == 'outOfStock' && listTitle != null && itemName != null) {
        final household = ref.read(currentHouseholdProvider).value;
        final currentUser = ref.read(userProfileProvider).value;
        if (household != null &&
            currentUser != null &&
            household.adminId != currentUser.uid) {
          final shopperName =
              currentUser.name.isNotEmpty ? currentUser.name : currentUser.email;
          // Fire-and-forget so offline/slow network never stalls the shopper toggle
          ref.read(notificationServiceProvider).sendItemOutOfStockNotification(
                listId: listId,
                listTitle: listTitle,
                itemName: itemName,
                note: note,
                shopperName: shopperName,
                adminUid: household.adminId,
                householdId: household.id,
                senderUid: currentUser.uid,
              );
        }
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Admin-only edit of an existing item's name, category, and optional photo.
  Future<void> updateItemInList({
    required String listId,
    required ShoppingItemModel item,
    File? newImageFile,
    bool removeImage = false,
  }) async {
    state = const AsyncValue.loading();
    String? resolvedImageUrl = item.imageUrl;
    if (removeImage) {
      resolvedImageUrl = null;
    } else if (newImageFile != null) {
      final uploaded =
          await ref.read(imageServiceProvider).uploadImage(newImageFile);
      if (uploaded == null) {
        state = AsyncValue.error(
          Exception('Failed to upload photo. Check your connection.'),
          StackTrace.current,
        );
        return;
      }
      resolvedImageUrl = uploaded;
    }

    final updatedItem = item.copyWith(
      imageUrl: resolvedImageUrl,
      clearImageUrl: removeImage,
    );

    final result = await AsyncValue.guard(
      () => repository.updateItemInList(
        listId: listId,
        updatedItem: updatedItem,
      ),
    );
    state = result;

    if (!result.hasError &&
        item.imageUrl != null &&
        item.imageUrl != resolvedImageUrl) {
      ref.read(imageServiceProvider).deleteImage(item.imageUrl);
    }
  }

  /// Deletes a single managed R2 image (fire-and-forget safe).
  Future<void> deleteImageUrl(String? imageUrl) async {
    await ref.read(imageServiceProvider).deleteImage(imageUrl);
  }

  /// Add a new item to an active list in real-time with optional photo attachment
  Future<void> addItemToList({
    required String listId,
    required String name,
    required String category,
    File? imageFile,
  }) async {
    final itemId = '${DateTime.now().millisecondsSinceEpoch}';
    String? imageUrl;

    if (imageFile != null) {
      imageUrl = await ref.read(imageServiceProvider).uploadImage(imageFile);
      if (imageUrl == null) {
        state = AsyncValue.error(
          Exception('Failed to upload photo. Check your connection.'),
          StackTrace.current,
        );
        return;
      }
    }

    final newItem = ShoppingItemModel(
      id: itemId,
      name: name.trim(),
      category: category,
      imageUrl: imageUrl,
    );

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => repository.addItemToList(listId: listId, item: newItem),
    );
  }

  /// Upload multiple photos to R2 and append each as a photo-only item in one atomic transaction.
  Future<({int added, int failed})> addPhotoItemsToList({
    required String listId,
    required String category,
    required List<File> imageFiles,
  }) async {
    if (imageFiles.isEmpty) return (added: 0, failed: 0);

    final urls =
        await ref.read(imageServiceProvider).uploadImagesBatch(imageFiles);
    final now = DateTime.now().millisecondsSinceEpoch;
    final newItems = <ShoppingItemModel>[];
    for (var i = 0; i < urls.length; i++) {
      final url = urls[i];
      if (url != null) {
        newItems.add(
          ShoppingItemModel(
            id: '${now}_$i',
            name: '',
            category: category,
            imageUrl: url,
          ),
        );
      }
    }

    if (newItems.isNotEmpty) {
      state = const AsyncValue.loading();
      final result = await AsyncValue.guard(
        () => repository.addItemsToList(listId: listId, items: newItems),
      );
      state = result;
      if (result.hasError) {
        return (added: 0, failed: imageFiles.length);
      }
    }

    return (added: newItems.length, failed: imageFiles.length - newItems.length);
  }

  /// Restore a previously removed item (preserving ID, photo, note, and status).
  Future<void> restoreItemToList({
    required String listId,
    required ShoppingItemModel item,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => repository.addItemToList(listId: listId, item: item),
    );
  }

  /// Remove an item from an active list in real-time. Returns true on success.
  Future<bool> removeItemFromList({
    required String listId,
    required String itemId,
  }) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => repository.removeItemFromList(listId: listId, itemId: itemId),
    );
    state = result;
    return !result.hasError;
  }

  /// Send update notification to assigned family user(s)
  Future<void> notifyListUpdated({
    required String listId,
    required String listTitle,
    required String assignedTo,
    required String assignedToName,
  }) async {
    final household = ref.read(currentHouseholdProvider).value;
    final currentUser = ref.read(userProfileProvider).value;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(notificationServiceProvider).sendListUpdateNotification(
            listId: listId,
            listTitle: listTitle,
            recipientUidOrSubgroup: assignedTo,
            recipientName: assignedToName,
            householdId: household?.id,
            senderUid: currentUser?.uid,
          ),
    );
  }

  /// Mark list as completed offline-safely and notify the household admin.
  /// Intentionally skips global loading state so offline writes never block other screens.
  Future<void> completeList(ShoppingListModel list) async {
    final household = ref.read(currentHouseholdProvider).value;
    final currentUser = ref.read(userProfileProvider).value;

    try {
      await repository.completeList(list.id);

      if (household != null &&
          currentUser != null &&
          household.adminId != currentUser.uid) {
        final boughtCount = list.items.where((i) => i.status == 'bought').length;
        final outOfStockCount =
            list.items.where((i) => i.status == 'outOfStock').length;
        final shopperName =
            currentUser.name.isNotEmpty ? currentUser.name : currentUser.email;
        ref.read(notificationServiceProvider).sendListCompletedNotification(
              listId: list.id,
              listTitle: list.title,
              shopperName: shopperName,
              boughtCount: boughtCount,
              totalCount: list.items.length,
              outOfStockCount: outOfStockCount,
              adminUid: household.adminId,
              householdId: household.id,
              senderUid: currentUser.uid,
            );
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Publish a draft list as active and notify the assigned recipient/subgroup.
  Future<void> publishDraftList({
    required String listId,
    required String listTitle,
    required String assignedTo,
    required String assignedToName,
  }) async {
    final user = ref.read(authStateProvider).value;
    final household = ref.read(currentHouseholdProvider).value;

    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => repository.publishDraftList(
        listId: listId,
        assignedTo: assignedTo,
        assignedToName: assignedToName,
      ),
    );
    state = result;

    if (!result.hasError && household != null && user != null) {
      ref.read(notificationServiceProvider).sendListCreatedNotification(
            listTitle: listTitle,
            recipientUidOrSubgroup: assignedTo,
            recipientName: assignedToName,
            householdId: household.id,
            senderUid: user.uid,
          );
    }
  }

  /// Delete a shopping list from Firestore and optionally clean up its R2 images.
  Future<void> deleteList(
    String listId, {
    Iterable<String?>? imageUrlsToDelete,
  }) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() => repository.deleteList(listId));
    state = result;

    if (!result.hasError && imageUrlsToDelete != null) {
      ref.read(imageServiceProvider).deleteImages(imageUrlsToDelete);
    }
  }

  /// Reassign a shopping list to a new recipient or subgroup
  Future<void> updateListAssignment({
    required String listId,
    required String listTitle,
    required String newAssignedTo,
    required String newAssignedToName,
  }) async {
    final user = ref.read(authStateProvider).value;
    final household = ref.read(currentHouseholdProvider).value;

    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => repository.updateListAssignment(
        listId: listId,
        assignedTo: newAssignedTo,
        assignedToName: newAssignedToName,
      ),
    );
    state = result;

    if (!result.hasError && household != null && user != null) {
      ref.read(notificationServiceProvider).sendListCreatedNotification(
            listTitle: listTitle,
            recipientUidOrSubgroup: newAssignedTo,
            recipientName: newAssignedToName,
            householdId: household.id,
            senderUid: user.uid,
          );
    }
  }
}

/// Provider for [ShoppingListController].
final shoppingListControllerProvider =
    StateNotifierProvider<ShoppingListController, AsyncValue<void>>((ref) {
  return ShoppingListController(
    repository: ref.watch(shoppingListRepositoryProvider),
    ref: ref,
  );
});
