import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:cached_network_image/cached_network_image.dart'; // Required
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../models/chat_model.dart';
import 'chat_screen.dart';

class ChatsListScreen extends StatelessWidget {
  const ChatsListScreen({super.key});

  // ... (_showDeleteOption and _confirmDeleteDialog are the same)
  void _showDeleteOption(BuildContext context, String chatId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 120,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red, size: 30),
                title: const Text(
                  "Delete Conversation",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDeleteDialog(context, chatId);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteDialog(BuildContext context, String chatId) {
    final myId = Provider.of<AuthService>(
      context,
      listen: false,
    ).currentUser!.uid;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete chat for me?"),
        content: const Text("This chat will be removed from your list."),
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
              ).deleteChat(chatId, myId);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myId = Provider.of<AuthService>(context).currentUser!.uid;
    final chatService = Provider.of<ChatService>(
      context,
      listen: false,
    ); // listen: false is fine
    return Scaffold(
      appBar: AppBar(title: const Text("Chats")),
      body: StreamBuilder<List<ChatModel>>(
        stream: chatService.getUserChats(myId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final chats = snapshot.data!;
          if (chats.isEmpty) {
            return const Center(child: Text("No messages yet."));
          }
          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              final otherId = chat.participants.firstWhere(
                (id) => id != myId,
                orElse: () => '',
              );
              if (otherId.isEmpty)
                return const SizedBox.shrink(); // Safety check

              final otherUser = chat.usersInfo[otherId];
              final otherUserName = otherUser?['name'] ?? 'Unknown';
              final otherUserAvatar =
                  otherUser?['avatar'] ?? ''; // Get avatar URL

              final Timestamp? timestamp =
                  chat.lastMessage['sentAt'] as Timestamp?;
              final DateTime sentTime = timestamp?.toDate() ?? DateTime.now();

              return ListTile(
                // --- (MODIFIED: Chat Avatar) ---
                leading: CircleAvatar(
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: otherUserAvatar.isNotEmpty
                      ? CachedNetworkImageProvider(otherUserAvatar)
                      : null,
                  child: otherUserAvatar.isEmpty
                      ? Text(otherUserName.isNotEmpty ? otherUserName[0] : '?')
                      : null,
                ),
                title: Text(otherUserName),
                subtitle: Text(
                  "${chat.relatedItem['title']} • ${chat.lastMessage['content']}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  timeago.format(sentTime),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        chatId: chat.chatId,
                        otherUserName: otherUserName,
                        otherUserId: otherId,
                      ),
                    ),
                  );
                },
                onLongPress: () => _showDeleteOption(context, chat.chatId),
              );
            },
          );
        },
      ),
    );
  }
}
