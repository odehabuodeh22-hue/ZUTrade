import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String content;
  final String type;
  final DateTime sentAt;
  final bool isRead;
  final List<String> deletedBy; // <--- جديد: قائمة من قاموا بحذف الرسالة

  MessageModel({
    required this.id,
    required this.senderId,
    required this.content,
    required this.type,
    required this.sentAt,
    this.isRead = false,
    this.deletedBy = const [], // قيمة افتراضية فارغة
  });

  factory MessageModel.fromMap(Map<String, dynamic> data, String id) {
    return MessageModel(
      id: id,
      senderId: data['senderId'] ?? '',
      content: data['content'] ?? '',
      type: data['type'] ?? 'text',
      sentAt: (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
      deletedBy: List<String>.from(data['deletedBy'] ?? []), // قراءة القائمة
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'content': content,
      'type': type,
      'sentAt': FieldValue.serverTimestamp(),
      'isRead': isRead,
      'deletedBy': deletedBy, // حفظ القائمة
    };
  }
}
