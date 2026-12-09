import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatly/core/services/notification_service.dart';

void main() {
  group('Notification System Unit Tests', () {
    test('FCM Household topic sanitization strips invalid characters', () {
      expect(
        NotificationService.sanitizeTopic('house-123_abc'),
        'household_house-123_abc',
      );
      expect(
        NotificationService.sanitizeTopic('house@#\$%123!'),
        'household_house____123_',
      );
      expect(
        NotificationService.sanitizeTopic('my household name'),
        'household_my_household_name',
      );
    });

    test('Local notification deterministic ID stays within 32-bit positive integer range', () {
      final id1 = NotificationService.generateNotificationId('New List', 'Groceries for Mom');
      final id2 = NotificationService.generateNotificationId('New List', 'Groceries for Mom');
      final id3 = NotificationService.generateNotificationId('Update List', 'Milk was bought');

      expect(id1, id2);
      expect(id1 >= 0, isTrue);
      expect(id1 <= 0x7FFFFFFF, isTrue);
      expect(id1 != id3, isTrue);
    });

    test('FCM v1 payload structure matches Google specs', () {
      final tokenPayload = NotificationService.buildFcmV1Payload(
        title: 'New List 🛒',
        body: 'Weekend Groceries',
        householdId: 'h1',
        recipientToken: 'fcm_token_xyz_123',
        senderUid: 'user_sender_99',
      );

      expect(tokenPayload['message']['token'], 'fcm_token_xyz_123');
      expect(tokenPayload['message']['topic'], isNull);
      expect(tokenPayload['message']['data']['senderUid'], 'user_sender_99');
      expect(tokenPayload['message']['android']['priority'], 'HIGH');
      expect(tokenPayload['message']['android']['direct_boot_ok'], isTrue);

      final encoded = jsonEncode(tokenPayload);
      expect(encoded.contains('"token":"fcm_token_xyz_123"'), isTrue);

      final topicPayload = NotificationService.buildFcmV1Payload(
        title: 'List Update',
        body: 'Apples bought',
        householdId: 'family group@2026',
        recipientToken: null,
      );

      expect(topicPayload['message']['topic'], 'household_family_group_2026');
      expect(topicPayload['message']['token'], isNull);
    });
  });
}
