import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart'; // Required
import '../services/database_service.dart';
import '../models/item_model.dart';
import '../models/user_model.dart';
import '../services/data_seeder.dart';
import 'item_details_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Admin Dashboard"),
          backgroundColor: Colors.redAccent,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: "Re-Seed Data",
              onPressed: () async {
                await DataSeeder().seedInitialData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Data Reseeded Successfully")),
                  );
                }
              },
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.list), text: "Items"),
              Tab(icon: Icon(Icons.people), text: "Users"),
            ],
          ),
        ),
        body: const TabBarView(children: [_ItemsTab(), _UsersTab()]),
      ),
    );
  }
}

class _ItemsTab extends StatelessWidget {
  const _ItemsTab();
  // ... _ItemsTab implementation is the same
  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);
    return StreamBuilder<List<ItemModel>>(
      stream: dbService.getItemsStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final items = snapshot.data!;
        if (items.isEmpty) return const Center(child: Text("No items found."));
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: ListTile(
                leading: SizedBox(
                  width: 50,
                  height: 50,
                  child:
                      (item.images.isNotEmpty &&
                          item.images.first.startsWith('http'))
                      ? Image.network(
                          item.images.first,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) =>
                              const Icon(Icons.broken_image),
                        )
                      : const Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                        ),
                ),
                title: Text(item.title, maxLines: 1),
                subtitle: Text("By: ${item.seller['name']}"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ItemDetailsScreen(item: item),
                    ),
                  );
                },
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDeleteItem(context, item, dbService),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteItem(
    BuildContext context,
    ItemModel item,
    DatabaseService db,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Item?"),
        content: Text("Force delete '${item.title}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await db.deleteItem(item.itemId);
            },
            child: const Text("DELETE", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab();

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);
    return StreamBuilder<List<UserModel>>(
      stream: dbService.getAllUsersStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return Center(child: Text("Error: ${snapshot.error}"));
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final users = snapshot.data!;
        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            final bool isMeAdmin = user.isAdmin;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              color: user.isActive ? Colors.white : Colors.red.shade50,
              child: ListTile(
                // --- (MODIFIED: User Avatar) ---
                leading: CircleAvatar(
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: user.profileImage.isNotEmpty
                      ? CachedNetworkImageProvider(user.profileImage)
                      : null,
                  child: user.profileImage.isEmpty
                      ? Icon(
                          isMeAdmin ? Icons.admin_panel_settings : Icons.person,
                          color: Colors.white,
                        )
                      : null,
                ),
                title: Text(
                  user.fullName,
                  style: TextStyle(
                    decoration: user.isActive
                        ? null
                        : TextDecoration.lineThrough,
                    color: user.isActive ? Colors.black : Colors.red,
                  ),
                ),
                subtitle: Text("${user.email}\n${user.phoneNumber}"),
                trailing: isMeAdmin
                    ? null
                    : Switch(
                        value: user.isActive,
                        onChanged: (val) {
                          _confirmToggleUser(context, user, dbService);
                        },
                      ),
              ),
            );
          },
        );
      },
    );
  }

  // ... (_confirmToggleUser implementation is the same)
  void _confirmToggleUser(
    BuildContext context,
    UserModel user,
    DatabaseService db,
  ) {
    final String action = user.isActive ? "Ban" : "Unban";
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("$action User?"),
        content: Text("Are you sure you want to $action '${user.fullName}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await db.toggleUserStatus(user.userId, user.isActive);
            },
            child: Text(
              action,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
