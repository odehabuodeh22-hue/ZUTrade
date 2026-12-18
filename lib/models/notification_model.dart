import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type; // 'chat', 'system', 'favorite'
  final bool isRead;
  final DateTime createdAt;
  final String? relatedItemId; // (اختياري) لمعرفة العنصر المرتبط بالإشعار
  final String? relatedChatId; // (اختياري) لمعرفة الشات المرتبط بالإشعار

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.relatedItemId,
    this.relatedChatId,
  });

  // تحويل من Firestore Document إلى Object
  factory NotificationModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      type: data['type'] ?? 'system',
      isRead: data['isRead'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      relatedItemId: data['relatedItemId'],
      relatedChatId: data['relatedChatId'],
    );
  }

  // تحويل من Object إلى Map للحفظ في Firestore (إذا لزم الأمر)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'type': type,
      'isRead': isRead,
      'createdAt': FieldValue.serverTimestamp(),
      'relatedItemId': relatedItemId,
      'relatedChatId': relatedChatId,
    };
  }
}
