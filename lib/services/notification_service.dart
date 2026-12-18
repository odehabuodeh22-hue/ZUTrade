import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';
import 'performance_tracker.dart'; // <--- استدعاء المتتبع

class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. إرسال إشعار (يتم تتبعه)
  Future<void> sendNotification({
    required String recipientId,
    required String title,
    required String body,
    required String type, // 'chat', 'system', 'favorite'
  }) {
    return FirebasePerformanceTracker.track(
      traceName: "notification_send",
      attributes: {'notification_type': type},
      functionToTrack: () => _db.collection('notifications').add({
        'recipientId': recipientId,
        'title': title,
        'body': body,
        'type': type,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  // 2. جلب إشعاراتي (Stream - لا يتم تتبعه بهذا النمط)
  Stream<List<NotificationModel>> myNotifications(String myId) {
    return _db
        .collection('notifications')
        .where('recipientId', isEqualTo: myId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => NotificationModel.fromSnapshot(doc))
              .toList(),
        );
  }

  // 3. تعليم الكل كمقروء (يتم تتبعه)
  Future<void> markAllAsRead(String userId) {
    return FirebasePerformanceTracker.track(
      traceName: "notification_mark_all_read",
      functionToTrack: () async {
        final querySnapshot = await _db
            .collection('notifications')
            .where('recipientId', isEqualTo: userId)
            .where('isRead', isEqualTo: false)
            .get();

        if (querySnapshot.docs.isEmpty) return;

        WriteBatch batch = _db.batch();
        for (var doc in querySnapshot.docs) {
          batch.update(doc.reference, {'isRead': true});
        }
        await batch.commit();
      },
    );
  }

  // 4. حذف جميع الإشعارات (يتم تتبعه)
  Future<void> clearAllNotifications(String userId) {
    return FirebasePerformanceTracker.track(
      traceName: "notification_clear_all",
      functionToTrack: () async {
        final querySnapshot = await _db
            .collection('notifications')
            .where('recipientId', isEqualTo: userId)
            .get();

        if (querySnapshot.docs.isEmpty) return;

        WriteBatch batch = _db.batch();
        for (var doc in querySnapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      },
    );
  }
}
