import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/firebase_providers.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(
    firestore: ref.watch(firebaseFirestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
    messaging: ref.watch(firebaseMessagingProvider),
  );
});

class NotificationService {
  static const String defaultWorkerUrl = String.fromEnvironment(
    'FCM_WORKER_URL',
    defaultValue: 'https://hatly-fcm-worker.ahmedkhoukh.workers.dev',
  );

  final FirebaseFirestore firestore;
  final FirebaseAuth? auth;
  final FirebaseMessaging? messaging;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<String>? _onTokenRefreshSub;
  String? _subscribedTopic;

  NotificationService({
    required this.firestore,
    this.auth,
    this.messaging,
  });

  /// Sanitizes a household ID into a valid FCM topic name.
  static String sanitizeTopic(String householdId) {
    return 'household_${householdId.replaceAll(RegExp(r'[^a-zA-Z0-9-_]'), '_')}';
  }

  /// Generates a deterministic 32-bit positive integer ID for local notifications.
  static int generateNotificationId(String title, String body) {
    return '$title:$body'.hashCode & 0x7FFFFFFF;
  }

  /// Builds an FCM HTTP v1 payload targeting a device token or household topic.
  static Map<String, dynamic> buildFcmV1Payload({
    required String title,
    required String body,
    required String householdId,
    String? recipientToken,
    String? senderUid,
  }) {
    final Map<String, dynamic> messagePayload = {
      "notification": {
        "title": title,
        "body": body,
      },
      "data": {
        "title": title,
        "body": body,
        "senderUid": senderUid ?? "",
        "type": "shopping_update",
        "click_action": "FLUTTER_NOTIFICATION_CLICK",
      },
      "android": {
        "priority": "HIGH",
        "direct_boot_ok": true,
        "notification": {
          "channel_id": "hatly_high_importance_channel",
          "sound": "default",
          "notification_priority": "PRIORITY_MAX",
        },
      },
    };

    if (recipientToken != null && recipientToken.isNotEmpty) {
      messagePayload["token"] = recipientToken;
    } else {
      messagePayload["topic"] = sanitizeTopic(householdId);
    }

    return {"message": messagePayload};
  }

  /// Initialize local notification channels & FCM permissions
  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      // 1. Request Push Notification permissions on mobile if messaging is available
      if (messaging != null) {
        final settings = await messaging!.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );

        debugPrint('FCM Notification permission status: ${settings.authorizationStatus}');
      }

      // 2. Initialize Local Notifications Plugin
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        settings: initSettings,
      );

      // Create high-importance Android Notification Channel
      const androidChannel = AndroidNotificationChannel(
        'hatly_high_importance_channel',
        'Hatly Shopping Notifications',
        description: 'Notifications for new and updated shopping lists.',
        importance: Importance.max,
      );

      final androidImpl = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidImpl != null) {
        await androidImpl.createNotificationChannel(androidChannel);
        // Request runtime POST_NOTIFICATIONS permission on Android 13+
        await androidImpl.requestNotificationsPermission();
      }

      // 3. Listen to Foreground FCM Messages
      await _onMessageSub?.cancel();
      _onMessageSub = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notification = message.notification;
        if (notification != null) {
          final notifId = message.messageId != null
              ? message.messageId.hashCode
              : (notification.title ?? '').hashCode;

          showLocalNotification(
            id: notifId & 0x7FFFFFFF,
            title: notification.title ?? 'Hatly Notification 🛒',
            body: notification.body ?? '',
          );
        }
      });
      _isInitialized = true;
    } catch (e) {
      debugPrint('NotificationService initialize error: $e');
    }
  }

  /// Show a native system notification banner on the device (Deduplicated by ID)
  Future<void> showLocalNotification({
    int? id,
    required String title,
    required String body,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'hatly_high_importance_channel',
        'Hatly Shopping Notifications',
        channelDescription: 'Notifications for new and updated shopping lists.',
        importance: Importance.max,
        priority: Priority.high,
        showWhen: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      );

      final notifId = id ?? generateNotificationId(title, body);

      await _localNotifications.show(
        id: notifId,
        title: title,
        body: body,
        notificationDetails: notificationDetails,
      );
    } catch (e) {
      debugPrint('Error showing local notification: $e');
    }
  }

  /// Save FCM device token for user in Firestore and listen for token refreshes
  Future<void> saveUserFcmToken(String uid, {String? existingToken}) async {
    try {
      if (messaging != null) {
        final token = await messaging!.getToken();
        if (token != null && token.isNotEmpty && token != existingToken) {
          debugPrint('====================================================');
          debugPrint('🔑 DEVICE FCM TOKEN saved for UID $uid: $token');
          debugPrint('====================================================');
          await firestore.collection('users').doc(uid).set({
            'fcmToken': token,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }

        // Listen for dynamic FCM token refreshes and auto-update Firestore
        await _onTokenRefreshSub?.cancel();
        _onTokenRefreshSub = messaging!.onTokenRefresh.listen((newToken) async {
          if (newToken.isNotEmpty && newToken != token) {
            debugPrint('🔑 DEVICE FCM TOKEN Refreshed for UID $uid: $newToken');
            await firestore.collection('users').doc(uid).set({
              'fcmToken': newToken,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
          }
        });
      }
    } catch (e) {
      debugPrint('Error saving FCM token: $e');
    }
  }

  /// Subscribe user device to Household FCM Topic
  Future<void> subscribeToHouseholdTopic(String householdId) async {
    try {
      if (messaging != null && householdId.isNotEmpty) {
        final sanitizedTopic = sanitizeTopic(householdId);
        await messaging!.subscribeToTopic(sanitizedTopic);
        _subscribedTopic = sanitizedTopic;
        debugPrint('Subscribed to FCM household topic: $sanitizedTopic');
      }
    } catch (e) {
      debugPrint('Error subscribing to FCM topic: $e');
    }
  }

  /// Cancels active token listeners and unsubscribes from the household FCM topic on sign-out.
  Future<void> cleanupOnSignOut() async {
    await _onTokenRefreshSub?.cancel();
    _onTokenRefreshSub = null;
    final topic = _subscribedTopic;
    _subscribedTopic = null;
    if (topic != null && messaging != null) {
      try {
        await messaging!.unsubscribeFromTopic(topic);
      } catch (e) {
        debugPrint('Error unsubscribing from FCM topic $topic: $e');
      }
    }
  }

  /// Resolve target FCM Tokens for recipient (Single User, Subgroup, or All Family), strictly excluding senderUid.
  Future<List<String>> _resolveTargetFcmTokens({
    required String recipientUidOrSubgroup,
    required String? householdId,
    required String? senderUid,
  }) async {
    final Set<String> targetTokens = {};
    try {
      final recipientRaw = recipientUidOrSubgroup.trim();
      final recipientClean = recipientRaw.toLowerCase();

      debugPrint('🔔 Resolving target tokens for recipient: "$recipientRaw", householdId: $householdId, senderUid: $senderUid');

      final Set<String> targetUids = {};

      if (householdId != null && householdId.isNotEmpty) {
        final householdDoc =
            await firestore.collection('households').doc(householdId).get();

        if (householdDoc.exists && householdDoc.data() != null) {
          final data = householdDoc.data()!;
          final List<dynamic> memberIds = data['memberIds'] as List<dynamic>? ?? [];
          final Map<String, dynamic> rawSubgroups =
              data['subgroups'] as Map<String, dynamic>? ?? {};

          // Check if recipient is "All Family"
          if (recipientClean == 'all' ||
              recipientClean == 'everyone' ||
              recipientClean == 'household' ||
              recipientClean == 'all family') {
            for (final id in memberIds) {
              final uidStr = id.toString().trim();
              if (senderUid == null || uidStr != senderUid) {
                targetUids.add(uidStr);
              }
            }
          } else {
            // Check if recipient matches a Subgroup name (e.g. "Sons", "Parents", "Sons Subgroup")
            bool matchedSubgroup = false;
            rawSubgroups.forEach((subgroupKey, memberList) {
              final keyClean = subgroupKey.toString().trim().toLowerCase();
              if (recipientClean == keyClean ||
                  recipientClean == '$keyClean subgroup' ||
                  recipientClean.startsWith(keyClean) ||
                  keyClean.startsWith(recipientClean)) {
                matchedSubgroup = true;
                if (memberList is List) {
                  for (final id in memberList) {
                    final uidStr = id.toString().trim();
                    if (senderUid == null || uidStr != senderUid) {
                      targetUids.add(uidStr);
                    }
                  }
                }
              }
            });

            // If not a subgroup or 'all', treat as a specific User UID or User Name
            if (!matchedSubgroup) {
              if (senderUid == null || recipientRaw != senderUid) {
                targetUids.add(recipientRaw);
              }
            }
          }
        }
      } else {
        // No household ID -> treat as single User UID
        if (senderUid == null || recipientRaw != senderUid) {
          targetUids.add(recipientRaw);
        }
      }

      debugPrint('🔔 Resolved target UIDs: $targetUids');

      // Fetch fcmTokens for all target UIDs in parallel (eliminating N+1 serial query latency)
      final userSnapshots = await Future.wait(
        targetUids.map((uid) async {
          try {
            final uDoc = await firestore.collection('users').doc(uid).get();
            if (uDoc.exists && uDoc.data() != null) {
              return uDoc.data()!['fcmToken'] as String?;
            } else {
              // Fallback query users collection by name
              final query = await firestore
                  .collection('users')
                  .where('name', isEqualTo: uid)
                  .limit(1)
                  .get();
              if (query.docs.isNotEmpty) {
                return query.docs.first.data()['fcmToken'] as String?;
              }
            }
          } catch (e) {
            debugPrint('Error fetching FCM token for UID $uid: $e');
          }
          return null;
        }),
      );

      for (final token in userSnapshots) {
        if (token != null && token.isNotEmpty) {
          targetTokens.add(token);
        }
      }
    } catch (e) {
      debugPrint('Error resolving target FCM tokens: $e');
    }

    debugPrint('🔔 Final resolved target FCM tokens count: ${targetTokens.length}');
    return targetTokens.toList();
  }

  /// Dispatches FCM HTTP v1 push notifications through the Hatly Cloudflare Worker
  /// authenticated with the signed-in user's Firebase Auth ID token.
  Future<void> sendFcmV1PushBatch({
    required String title,
    required String body,
    required String householdId,
    required List<String> recipientTokens,
    String? senderUid,
  }) async {
    if (recipientTokens.isEmpty) return;

    final idToken = await auth?.currentUser?.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      debugPrint('FCM Worker push skipped: user not signed in.');
      return;
    }

    final workerBase = defaultWorkerUrl.replaceAll(RegExp(r'/+$'), '');
    final endpoint = Uri.parse('$workerBase/send');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client
          .postUrl(endpoint)
          .timeout(const Duration(seconds: 15));
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $idToken');
      request.write(jsonEncode({
        'title': title,
        'body': body,
        'householdId': householdId,
        'recipientTokens': recipientTokens,
        'senderUid': senderUid ?? '',
      }));

      final response =
          await request.close().timeout(const Duration(seconds: 15));
      final responseBody = await response.transform(utf8.decoder).join();
      debugPrint(
        'FCM Worker Status Code: ${response.statusCode} | Body: $responseBody',
      );
    } catch (e) {
      debugPrint('FCM Worker push error: $e');
    } finally {
      client.close(force: true);
    }
  }

  /// Push a real-time list update notification to assigned family member(s).
  Future<void> sendListUpdateNotification({
    required String listId,
    required String listTitle,
    required String recipientUidOrSubgroup,
    required String recipientName,
    String? householdId,
    String? senderUid,
  }) async {
    try {
      // 1. Update shopping_lists document timestamp and metadata
      await firestore.collection('shopping_lists').doc(listId).update({
        'lastUpdatedMessage': 'List updated by family owner',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 2. Write notification entry in Firestore notifications collection
      final docRef = firestore.collection('notifications').doc();
      final title = 'Shopping List Updated 🛒';
      final body = 'The list "$listTitle" has been updated by the family owner.';

      await docRef.set({
        'id': docRef.id,
        'listId': listId,
        'title': title,
        'body': body,
        'recipient': recipientUidOrSubgroup,
        'recipientName': recipientName,
        'householdId': householdId ?? '',
        'senderUid': senderUid ?? '',
        'type': 'list_updated',
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(DateTime.now().add(const Duration(days: 30))),
        'isRead': false,
      });

      // 3. Resolve FCM tokens for intended recipients (strictly excluding senderUid / Owner!)
      final targetTokens = await _resolveTargetFcmTokens(
        recipientUidOrSubgroup: recipientUidOrSubgroup,
        householdId: householdId,
        senderUid: senderUid,
      );

      if (targetTokens.isNotEmpty) {
        // 4. Dispatch high-priority FCM v1 Push via Cloudflare Worker
        await sendFcmV1PushBatch(
          title: title,
          body: body,
          householdId: householdId ?? '',
          recipientTokens: targetTokens,
          senderUid: senderUid,
        );
      }
    } catch (e) {
      debugPrint('Error in sendListUpdateNotification: $e');
    }
  }

  Future<void> _dispatchNotification({
    String? listId,
    required String title,
    required String body,
    required String recipientUidOrSubgroup,
    required String recipientName,
    required String type,
    String? householdId,
    String? senderUid,
  }) async {
    try {
      final docRef = firestore.collection('notifications').doc();
      await docRef.set({
        'id': docRef.id,
        'listId': ?listId,
        'title': title,
        'body': body,
        'recipient': recipientUidOrSubgroup,
        'recipientName': recipientName,
        'householdId': householdId ?? '',
        'senderUid': senderUid ?? '',
        'type': type,
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt':
            Timestamp.fromDate(DateTime.now().add(const Duration(days: 30))),
        'isRead': false,
      });

      final targetTokens = await _resolveTargetFcmTokens(
        recipientUidOrSubgroup: recipientUidOrSubgroup,
        householdId: householdId,
        senderUid: senderUid,
      );

      if (targetTokens.isNotEmpty) {
        await sendFcmV1PushBatch(
          title: title,
          body: body,
          householdId: householdId ?? '',
          recipientTokens: targetTokens,
          senderUid: senderUid,
        );
      }
    } catch (e) {
      debugPrint('Error dispatching $type notification: $e');
    }
  }

  /// Push a real-time list creation notification to assigned family member(s).
  Future<void> sendListCreatedNotification({
    required String listTitle,
    required String recipientUidOrSubgroup,
    required String recipientName,
    String? householdId,
    String? senderUid,
  }) {
    return _dispatchNotification(
      title: 'New Shopping List! 🛒',
      body: 'New list "$listTitle" was created for $recipientName',
      recipientUidOrSubgroup: recipientUidOrSubgroup,
      recipientName: recipientName,
      type: 'list_created',
      householdId: householdId,
      senderUid: senderUid,
    );
  }

  /// Push a notification to the household admin when a shopper finishes a list.
  Future<void> sendListCompletedNotification({
    required String listId,
    required String listTitle,
    required String shopperName,
    required int boughtCount,
    required int totalCount,
    required int outOfStockCount,
    required String adminUid,
    required String householdId,
    required String senderUid,
  }) async {
    if (adminUid.isEmpty || adminUid == senderUid) return;
    final body = outOfStockCount > 0
        ? '$shopperName finished "$listTitle" ($boughtCount/$totalCount bought, $outOfStockCount out of stock)'
        : '$shopperName finished "$listTitle" ($boughtCount/$totalCount bought)';
    await _dispatchNotification(
      listId: listId,
      title: 'Shopping Finished! ✅',
      body: body,
      recipientUidOrSubgroup: adminUid,
      recipientName: 'Admin',
      type: 'list_completed',
      householdId: householdId,
      senderUid: senderUid,
    );
  }

  /// Push a notification to the household admin when a shopper flags an item out of stock.
  Future<void> sendItemOutOfStockNotification({
    required String listId,
    required String listTitle,
    required String itemName,
    String? note,
    required String shopperName,
    required String adminUid,
    required String householdId,
    required String senderUid,
  }) async {
    if (adminUid.isEmpty || adminUid == senderUid) return;
    final trimmedNote = note?.trim();
    final body = (trimmedNote != null && trimmedNote.isNotEmpty)
        ? '$shopperName flagged "$itemName" in "$listTitle": $trimmedNote'
        : '$shopperName flagged "$itemName" out of stock in "$listTitle"';
    await _dispatchNotification(
      listId: listId,
      title: 'Item Out of Stock ⚠️',
      body: body,
      recipientUidOrSubgroup: adminUid,
      recipientName: 'Admin',
      type: 'item_out_of_stock',
      householdId: householdId,
      senderUid: senderUid,
    );
  }
}
