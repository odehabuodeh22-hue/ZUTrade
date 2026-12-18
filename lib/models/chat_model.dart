import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  final String chatId;
  final List<String> participants;
  final Map<String, dynamic> usersInfo;
  final Map<String, dynamic> lastMessage;
  final Map<String, dynamic> relatedItem;
  final List<String> deletedBy; // <--- جديد: لإخفاء المحادثة

  ChatModel({
    required this.chatId,
    required this.participants,
    required this.usersInfo,
    required this.lastMessage,
    required this.relatedItem,
    this.deletedBy = const [],
  });

  factory ChatModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatModel(
      chatId: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      usersInfo: Map<String, dynamic>.from(data['usersInfo'] ?? {}),
      lastMessage: Map<String, dynamic>.from(data['lastMessage'] ?? {}),
      relatedItem: Map<String, dynamic>.from(data['relatedItem'] ?? {}),
      deletedBy: List<String>.from(data['deletedBy'] ?? []), // قراءة القائمة
    );
  }
}
