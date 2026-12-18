import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/item_model.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/database_service.dart';
import 'chat_screen.dart';

class ItemDetailsScreen extends StatefulWidget {
  final ItemModel item;
  const ItemDetailsScreen({super.key, required this.item});

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUser = authService.currentUser;

    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text("Please login first.")));
    }

    final dbService = Provider.of<DatabaseService>(context, listen: false);

    return StreamBuilder<ItemModel>(
      stream: dbService.getItemStream(widget.item.itemId),
      initialData: widget.item,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text("Item deleted")),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final item = snapshot.data!;
        final sellerId = item.seller['id']?.toString() ?? '';
        final sellerName = item.seller['name']?.toString() ?? 'Unknown';
        // --- (ADDED) Get seller avatar URL ---
        final sellerAvatar = item.seller['avatar']?.toString() ?? '';
        final isOwner = currentUser.uid == sellerId;

        return Scaffold(
          appBar: AppBar(
            title: const Text("Details"),
            actions: [
              if (!isOwner)
                StreamBuilder<bool>(
                  stream: dbService.isItemFavorite(
                    currentUser.uid,
                    item.itemId,
                  ),
                  builder: (context, favSnapshot) {
                    final isFav = favSnapshot.data ?? false;
                    return IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: Colors.red,
                      ),
                      onPressed: () async {
                        await dbService.toggleFavorite(currentUser.uid, item);
                      },
                    );
                  },
                ),
              if (isOwner)
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.grey),
                  onPressed: () => _confirmDelete(context, item.itemId),
                ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 250,
                  width: double.infinity,
                  child: item.images.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: item.images.first,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) => const Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
                          ),
                        )
                      : Container(
                          color: Colors.red.shade50,
                          child: const Icon(
                            Icons.picture_as_pdf, // Your original PDF icon
                            size: 80,
                            color: Color.fromARGB(255, 250, 84, 84),
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            item.price == 0 ? "FREE" : "${item.price} JOD",
                            style: const TextStyle(
                              fontSize: 20,
                              color: Color(0xFF1E88E5),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (item.faculty['name'] != null)
                            Chip(
                              label: Text(item.faculty['name']),
                              backgroundColor: Colors.blue[50],
                            ),
                          if (item.major['name'] != null)
                            Chip(
                              label: Text(item.major['name']),
                              backgroundColor: Colors.orange[50],
                            ),
                          if (item.isDigital)
                            const Chip(
                              label: Text("PDF / Digital"),
                              backgroundColor: Colors.purple,
                              labelStyle: TextStyle(color: Colors.white),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Description",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description.isEmpty
                            ? "No description provided."
                            : item.description,
                        style: const TextStyle(color: Colors.grey, height: 1.5),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            // --- (MODIFIED) Display seller avatar ---
                            CircleAvatar(
                              radius: 25,
                              backgroundColor: Colors.blue.shade100,
                              backgroundImage: sellerAvatar.isNotEmpty
                                  ? CachedNetworkImageProvider(sellerAvatar)
                                  : null,
                              child: sellerAvatar.isEmpty
                                  ? Text(
                                      sellerName.isNotEmpty
                                          ? sellerName[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        color: Colors.blue,
                                        fontSize: 20,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sellerName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "Posted ${DateFormat.yMMMd().format(item.createdAt)}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.grey.shade200, blurRadius: 10),
              ],
            ),
            child: isOwner
                ? OutlinedButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text("Edit Item"),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () => _showEditDialog(context, item, dbService),
                  )
                : _buildActionButtons(context, item, currentUser.uid),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    ItemModel item,
    String myId,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.isDigital && item.digitalFileUrl != null) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text("Download PDF"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () async {
                if (item.digitalFileUrl == null) return;
                final Uri url = Uri.parse(item.digitalFileUrl!);
                try {
                  if (!await launchUrl(
                    url,
                    mode: LaunchMode.externalApplication,
                  )) {
                    throw 'Could not launch $url';
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Could not open the file.")),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.chat),
            label: const Text("Chat with Seller"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () async {
              final sellerId = item.seller['id'];
              final sellerName = item.seller['name'] ?? 'Seller';
              if (sellerId == null || sellerId.toString().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Error: Seller information is missing."),
                  ),
                );
                return;
              }
              final chatService = Provider.of<ChatService>(
                context,
                listen: false,
              );
              final dbService = Provider.of<DatabaseService>(
                context,
                listen: false,
              );

              // --- (MODIFIED) Pass current user's avatar when starting a chat ---
              final myUserDoc = await dbService.getUser(myId);
              final myRealName = myUserDoc?.fullName ?? "Me";
              final myAvatar = myUserDoc?.profileImage ?? ''; // Get my avatar
              final myInfo = {'name': myRealName, 'avatar': myAvatar};

              final sellerInfo = item.seller;
              final itemInfo = {
                'id': item.itemId,
                'title': item.title,
                'img': item.images.isNotEmpty ? item.images.first : '',
              };

              try {
                String chatId = await chatService.startChat(
                  currentUserId: myId,
                  peerId: sellerId,
                  currentUserInfo: myInfo,
                  peerUserInfo: sellerInfo,
                  itemInfo: itemInfo,
                );
                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        chatId: chatId,
                        otherUserName: sellerName,
                        otherUserId: sellerId,
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Failed to start chat: $e")),
                  );
                }
              }
            },
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, String itemId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Item?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await Provider.of<DatabaseService>(
                context,
                listen: false,
              ).deleteItem(itemId);
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    ItemModel item,
    DatabaseService dbService,
  ) {
    final priceCtrl = TextEditingController(text: item.price.toString());
    final descCtrl = TextEditingController(text: item.description);
    bool isLoading = false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Edit Item"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Price (JOD)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: "Description",
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        setState(() => isLoading = true);
                        await dbService.updateItem(item.itemId, {
                          'price': double.tryParse(priceCtrl.text) ?? 0.0,
                          'description': descCtrl.text.trim(),
                        });
                        setState(() => isLoading = false);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Save"),
              ),
            ],
          );
        },
      ),
    );
  }
}
