import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import 'notification_service.dart'; // <--- إضافة: استدعاء سيرفس الإشعارات

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. بدء محادثة (لم تتغير)
  Future<String> startChat({
    required String currentUserId,
    required String peerId,
    required Map<String, dynamic> currentUserInfo,
    required Map<String, dynamic> peerUserInfo,
    required Map<String, dynamic> itemInfo,
  }) async {
    final QuerySnapshot existingChats = await _db
        .collection('chats')
        .where('participants', arrayContains: currentUserId)
        .get();

    for (var doc in existingChats.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final participants = List<String>.from(data['participants']);
      final relatedItemId = data['relatedItem'] != null
          ? data['relatedItem']['id']
          : null;

      if (participants.contains(peerId) && relatedItemId == itemInfo['id']) {
        await doc.reference.update({
          'deletedBy': FieldValue.arrayRemove([currentUserId]),
        });
        return doc.id;
      }
    }

    DocumentReference chatRef = _db.collection('chats').doc();
    await chatRef.set({
      'participants': [currentUserId, peerId],
      'usersInfo': {currentUserId: currentUserInfo, peerId: peerUserInfo},
      'relatedItem': itemInfo,
      'lastMessage': {
        'content': 'Started a conversation',
        'sentAt': FieldValue.serverTimestamp(),
        'isRead': false,
      },
      'createdAt': FieldValue.serverTimestamp(),
      'deletedBy': [],
    });
    return chatRef.id;
  }

  // 2. إرسال رسالة (تم التعديل لإرسال إشعار)
  Future<void> sendMessage(
    String chatId,
    MessageModel message,
    String receiverId, // <--- تعديل: استقبال آيدي المستلم
    String senderName, // <--- تعديل: استقبال اسم المرسل
  ) async {
    // أ- حفظ الرسالة
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add(message.toMap());

    // ب- تحديث آخر رسالة
    await _db.collection('chats').doc(chatId).update({
      'lastMessage': {
        'content': message.type == 'image' ? '📷 Image' : message.content,
        'senderId': message.senderId,
        'sentAt': FieldValue.serverTimestamp(),
        'isRead': false,
      },
      'deletedBy': [],
    });

    // ج- إرسال الإشعار للطرف الآخر (الإضافة الجديدة)
    if (message.senderId != receiverId) {
      await NotificationService().sendNotification(
        recipientId: receiverId,
        title: senderName, // يظهر اسم المرسل كعنوان
        body: message.type == 'image' ? 'Sent an image' : message.content,
        type: 'chat',
      );
    }
  }

  // 3. جلب المحادثات (لم تتغير)
  Stream<List<ChatModel>> getUserChats(String uid) {
    return _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .orderBy('lastMessage.sentAt', descending: true)
        .snapshots()
        .map((snap) {
          final allChats = snap.docs
              .map((doc) => ChatModel.fromSnapshot(doc))
              .toList();
          return allChats
              .where((chat) => !chat.deletedBy.contains(uid))
              .toList();
        });
  }

  // 4. جلب الرسائل (لم تتغير)
  Stream<List<MessageModel>> getMessages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // دوال الحذف (لم تتغير)
  Future<void> deleteMessage(
    String chatId,
    String messageId,
    String myId,
  ) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .update({
          'deletedBy': FieldValue.arrayUnion([myId]),
        });
  }

  Future<void> deleteChat(String chatId, String myId) async {
    await _db.collection('chats').doc(chatId).update({
      'deletedBy': FieldValue.arrayUnion([myId]),
    });
  }

  Future<void> deleteMessageForEveryone(String chatId, String messageId) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }
}
