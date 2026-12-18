import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../services/notification_service.dart';
import '../services/auth_service.dart';
import '../models/notification_model.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // تعليم الإشعارات كمقروءة عند الفتح
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final myId = Provider.of<AuthService>(
        context,
        listen: false,
      ).currentUser?.uid;
      if (myId != null) {
        NotificationService().markAllAsRead(myId);
      }
    });
  }

  // دالة إظهار نافذة التأكيد والحذف
  void _confirmClearAll(BuildContext context, String myId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Clear All Notifications?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // إغلاق النافذة
              await NotificationService().clearAllNotifications(myId);
            },
            child: const Text("Clear", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myId = Provider.of<AuthService>(context).currentUser?.uid;
    if (myId == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        actions: [
          // (جديد) زر مسح الإشعارات
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            tooltip: "Clear All",
            onPressed: () => _confirmClearAll(context, myId),
          ),
        ],
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: NotificationService().myNotifications(myId),
        builder: (context, snapshot) {
          // 1. حالة الخطأ
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          // 2. حالة الانتظار
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 3. البيانات فارغة
          final notifs = snapshot.data ?? [];
          if (notifs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    "No notifications yet",
                    style: TextStyle(color: Colors.grey, fontSize: 18),
                  ),
                ],
              ),
            );
          }

          // 4. عرض القائمة
          return ListView.separated(
            itemCount: notifs.length,
            separatorBuilder: (ctx, i) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final n = notifs[index];
              return Container(
                color: n.isRead
                    ? Colors.transparent
                    : Colors.blue.withOpacity(0.05),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: n.type == 'chat'
                        ? Colors.blue.withOpacity(0.1)
                        : (n.type == 'favorite'
                              ? Colors.red.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1)),
                    child: Icon(
                      n.type == 'chat'
                          ? Icons.chat
                          : (n.type == 'favorite'
                                ? Icons.favorite
                                : Icons.info),
                      color: n.type == 'chat'
                          ? Colors.blue
                          : (n.type == 'favorite' ? Colors.red : Colors.orange),
                    ),
                  ),
                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontWeight: n.isRead
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(n.body),
                  trailing: Text(
                    timeago.format(n.createdAt, locale: 'en_short'),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
