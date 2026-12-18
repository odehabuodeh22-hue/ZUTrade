import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/chat_service.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart'; // <--- إضافة
import '../models/message_model.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String otherUserName;
  final String otherUserId; // <--- تعديل: إضافة المتغير

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherUserName,
    required this.otherUserId, // <--- مطلوب
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgController = TextEditingController();

  void _sendMessage() async {
    // <--- أصبحت async
    if (_msgController.text.trim().isEmpty) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final dbService = Provider.of<DatabaseService>(context, listen: false);

    final myId = authService.currentUser!.uid;

    // <--- إضافة: جلب اسمي لإرساله في الإشعار
    final myUserDoc = await dbService.getUser(myId);
    final myName = myUserDoc?.fullName ?? "User";

    final msg = MessageModel(
      id: '',
      senderId: myId,
      content: _msgController.text.trim(),
      type: 'text',
      sentAt: DateTime.now(),
    );

    // <--- تعديل: تمرير البيانات الجديدة
    await Provider.of<ChatService>(
      context,
      listen: false,
    ).sendMessage(widget.chatId, msg, widget.otherUserId, myName);

    _msgController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final myId = Provider.of<AuthService>(
      context,
      listen: false,
    ).currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(widget.otherUserName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: Provider.of<ChatService>(
                context,
              ).getMessages(widget.chatId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final allMsgs = snapshot.data!;
                final msgs = allMsgs
                    .where((m) => !m.deletedBy.contains(myId))
                    .toList();

                return ListView.builder(
                  reverse: true,
                  itemCount: msgs.length,
                  itemBuilder: (context, index) {
                    final msg = msgs[index];
                    final isMe = msg.senderId == myId;
                    return MessageBubble(
                      message: msg,
                      isMe: isMe,
                      chatId: widget.chatId,
                      myId: myId,
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ... (كود MessageBubble يبقى كما هو بدون تغيير)
class MessageBubble extends StatefulWidget {
  final MessageModel message;
  final bool isMe;
  final String chatId;
  final String myId;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.chatId,
    required this.myId,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  bool _showTime = false;

  void _showDeleteOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: widget.isMe ? 180 : 120,
          child: Column(
            children: [
              if (widget.isMe)
                ListTile(
                  leading: const Icon(
                    Icons.delete_forever,
                    color: Colors.red,
                    size: 30,
                  ),
                  title: const Text(
                    "Delete for Everyone",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDeleteForEveryone();
                  },
                ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: Colors.grey,
                  size: 30,
                ),
                title: const Text(
                  "Delete for Me",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDeleteForMe();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteForMe() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete for Me?"),
        content: const Text("This message will be hidden from your chat only."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await Provider.of<ChatService>(
                context,
                listen: false,
              ).deleteMessage(widget.chatId, widget.message.id, widget.myId);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteForEveryone() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete for Everyone?"),
        content: const Text(
          "This message will be permanently deleted for all participants.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await Provider.of<ChatService>(
                context,
                listen: false,
              ).deleteMessageForEveryone(widget.chatId, widget.message.id);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: widget.isMe
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _showTime = !_showTime),
          onLongPress: _showDeleteOptions,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.isMe ? Colors.blue : Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            child: Text(
              widget.message.content,
              style: TextStyle(
                color: widget.isMe ? Colors.white : Colors.black,
                fontSize: 16,
              ),
            ),
          ),
        ),
        if (_showTime)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Text(
              DateFormat('h:mm a').format(widget.message.sentAt),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
      ],
    );
  }
}
