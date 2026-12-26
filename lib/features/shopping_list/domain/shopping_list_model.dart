import 'shopping_item_model.dart';

class ShoppingListModel {
  final String id;
  final String householdId;
  final String title;
  final String createdBy;
  final String assignedTo; // 'All', 'Sons', 'Parents', or userUid
  final String assignedToName; // Display target name
  final String status; // 'draft', 'active', 'completed'
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ShoppingItemModel> items;
  final bool hasPendingWrites;

  const ShoppingListModel({
    required this.id,
    required this.householdId,
    required this.title,
    required this.createdBy,
    required this.assignedTo,
    required this.assignedToName,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
    required this.items,
    this.hasPendingWrites = false,
  });

  factory ShoppingListModel.fromMap(
    Map<String, dynamic> map,
    String id, {
    bool hasPendingWrites = false,
  }) {
    final rawItems = map['items'] as List? ?? [];
    final rawStatuses = map['itemStatuses'] as Map?;
    final parsedItems = rawItems.map((e) {
      final item =
          ShoppingItemModel.fromMap(Map<String, dynamic>.from(e as Map));
      if (rawStatuses != null && rawStatuses[item.id] is Map) {
        final statusEntry =
            Map<String, dynamic>.from(rawStatuses[item.id] as Map);
        final mergedStatus = statusEntry['status'] as String? ?? item.status;
        final String? mergedNote;
        if (statusEntry.containsKey('note')) {
          mergedNote = statusEntry['note'] as String?;
        } else if (mergedStatus == 'outOfStock') {
          mergedNote = item.note;
        } else {
          // Clear legacy out-of-stock notes once toggled back to bought/pending.
          mergedNote = null;
        }
        return item.copyWith(
          status: mergedStatus,
          note: mergedNote,
          clearNote: mergedNote == null,
        );
      }
      return item;
    }).toList();

    return ShoppingListModel(
      id: id,
      householdId: map['householdId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      createdBy: map['createdBy'] as String? ?? '',
      assignedTo: map['assignedTo'] as String? ?? 'All',
      assignedToName: map['assignedToName'] as String? ?? 'الجميع / All',
      status: map['status'] as String? ?? 'active',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is DateTime
              ? map['createdAt'] as DateTime
              : (map['createdAt'] as dynamic).toDate() as DateTime)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] is DateTime
              ? map['updatedAt'] as DateTime
              : (map['updatedAt'] as dynamic).toDate() as DateTime)
          : DateTime.now(),
      items: parsedItems,
      hasPendingWrites: hasPendingWrites,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'householdId': householdId,
      'title': title,
      'createdBy': createdBy,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'items': items.map((e) => e.toMap()).toList(),
    };
  }

  ShoppingListModel copyWith({
    String? id,
    String? householdId,
    String? title,
    String? createdBy,
    String? assignedTo,
    String? assignedToName,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ShoppingItemModel>? items,
  }) {
    return ShoppingListModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      title: title ?? this.title,
      createdBy: createdBy ?? this.createdBy,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToName: assignedToName ?? this.assignedToName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }
}
