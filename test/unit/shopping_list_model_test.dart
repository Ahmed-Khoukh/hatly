import 'package:flutter_test/flutter_test.dart';
import 'package:hatly/features/shopping_list/domain/shopping_item_model.dart';
import 'package:hatly/features/shopping_list/domain/shopping_list_model.dart';

void main() {
  group('ShoppingListModel Unit Tests', () {
    test('ShoppingListModel serialization and item updates', () {
      final now = DateTime.now();
      final item1 = const ShoppingItemModel(
        id: 'ITEM_1',
        name: 'حليب',
        category: 'Supermarket',
        status: 'bought',
      );
      final item2 = const ShoppingItemModel(
        id: 'ITEM_2',
        name: 'بانادول',
        category: 'Pharmacy',
        status: 'pending',
      );

      final list = ShoppingListModel(
        id: 'LIST_100',
        householdId: 'HH_1',
        title: 'مشتريات كارفور',
        createdBy: 'MOTHER_UID',
        assignedTo: 'Sons',
        assignedToName: 'الأبناء / Sons',
        status: 'active',
        createdAt: now,
        updatedAt: now,
        items: [item1, item2],
      );

      expect(list.id, equals('LIST_100'));
      expect(list.items.length, equals(2));
      expect(list.assignedTo, equals('Sons'));

      final toMap = list.toMap();
      expect(toMap['title'], equals('مشتريات كارفور'));
      expect((toMap['items'] as List).length, equals(2));
    });

    test('ShoppingItemModel serialization with imageUrl and copyWith', () {
      const itemWithPhoto = ShoppingItemModel(
        id: 'ITEM_3',
        name: 'جبنة فيتا',
        category: 'Supermarket',
        status: 'pending',
        note: 'العلبة الزرقاء',
        imageUrl: 'https://firebasestorage.googleapis.com/test_feta.jpg',
      );

      final map = itemWithPhoto.toMap();
      expect(map['id'], equals('ITEM_3'));
      expect(map['name'], equals('جبنة فيتا'));
      expect(map['note'], equals('العلبة الزرقاء'));
      expect(map['imageUrl'], equals('https://firebasestorage.googleapis.com/test_feta.jpg'));

      final parsed = ShoppingItemModel.fromMap(map);
      expect(parsed.id, equals('ITEM_3'));
      expect(parsed.name, equals('جبنة فيتا'));
      expect(parsed.imageUrl, equals('https://firebasestorage.googleapis.com/test_feta.jpg'));

      final updated = parsed.copyWith(
        status: 'bought',
        imageUrl: 'https://firebasestorage.googleapis.com/updated_feta.jpg',
      );
      expect(updated.status, equals('bought'));
      expect(updated.note, equals('العلبة الزرقاء'));
      expect(updated.imageUrl, equals('https://firebasestorage.googleapis.com/updated_feta.jpg'));

      final cleared = updated.copyWith(status: 'pending', clearNote: true);
      expect(cleared.status, equals('pending'));
      expect(cleared.note, isNull);

      final imageCleared = updated.copyWith(clearImageUrl: true);
      expect(imageCleared.imageUrl, isNull);
    });

    test('itemStatuses map overlays items cleanly and clears legacy notes', () {
      final list = ShoppingListModel.fromMap(
        {
          'householdId': 'HH_1',
          'title': 'Weekly',
          'createdBy': 'ADMIN',
          'assignedTo': 'All',
          'assignedToName': 'All Family',
          'status': 'active',
          'items': [
            {'id': '1', 'name': 'Milk', 'category': 'Supermarket', 'status': 'pending'},
            {
              'id': '2',
              'name': 'Bread',
              'category': 'Bakery',
              'status': 'outOfStock',
              'note': 'Old note',
            },
            {'id': '3', 'name': 'Eggs', 'category': 'Supermarket', 'status': 'pending'},
          ],
          'itemStatuses': {
            '1': {'status': 'bought'},
            '2': {'status': 'bought'},
            '3': {'status': 'outOfStock', 'note': 'None left'},
          },
        },
        'LIST_2',
        hasPendingWrites: true,
      );

      expect(list.hasPendingWrites, isTrue);
      expect(list.toMap().containsKey('hasPendingWrites'), isFalse);
      expect(list.items[0].status, equals('bought'));
      expect(list.items[1].status, equals('bought'));
      expect(list.items[1].note, isNull);
      expect(list.items[2].status, equals('outOfStock'));
      expect(list.items[2].note, equals('None left'));
    });

    test('draft status defaults hasPendingWrites false and round-trips', () {
      final draft = ShoppingListModel.fromMap(
        {
          'householdId': 'HH_1',
          'title': 'Later',
          'createdBy': 'ADMIN',
          'assignedTo': '',
          'assignedToName': '',
          'status': 'draft',
          'items': [],
        },
        'DRAFT_1',
      );

      expect(draft.status, equals('draft'));
      expect(draft.assignedTo, isEmpty);
      expect(draft.hasPendingWrites, isFalse);
      expect(draft.toMap()['status'], equals('draft'));
    });
  });
}
