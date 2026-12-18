import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/item_model.dart';
import '../widgets/item_card.dart';
import 'search_screen.dart';
import 'notifications_screen.dart';
// إضافة الـ Imports المطلوبة
import '../services/notification_service.dart';
import '../services/auth_service.dart';
import '../models/notification_model.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String? _selectedCategoryId;

  final List<Map<String, dynamic>> _categories = [
    {'label': 'All', 'id': null},
    {'label': 'Books', 'id': 'cat_books'},
    {'label': 'Summaries & Notes', 'id': 'cat_summaries'},
    {'label': 'Past Exams', 'id': 'cat_past_exams'},
    {'label': 'Tools & Stationery', 'id': 'cat_tools'},
    {'label': 'Electronics', 'id': 'cat_electronics'},
    {'label': 'Other', 'id': 'cat_other'},
  ];

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);
    final myId = Provider.of<AuthService>(
      context,
      listen: false,
    ).currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "ZuTrade",
          style: TextStyle(
            color: Color(0xFF1E88E5),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // <--- تعديل: أيقونة الإشعارات مع النقطة الحمراء
          if (myId != null)
            StreamBuilder<List<NotificationModel>>(
              stream: NotificationService().myNotifications(myId),
              builder: (context, snapshot) {
                bool hasUnread = false;
                if (snapshot.hasData) {
                  // فحص هل يوجد أي إشعار غير مقروء
                  hasUnread = snapshot.data!.any((n) => !n.isRead);
                }
                return Stack(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.notifications_none),
                    ),
                    if (hasUnread)
                      Positioned(
                        right: 11,
                        top: 11,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 10,
                            minHeight: 10,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SearchScreen(autofocus: true),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Colors.grey),
                    SizedBox(width: 10),
                    Text(
                      "Search for books, notes...",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // 2. Categories List
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategoryId == cat['id'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(cat['label']),
                    selected: isSelected,
                    selectedColor: const Color(0xFF1E88E5),
                    backgroundColor: Colors.grey[200],
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                    onSelected: (bool selected) {
                      setState(() {
                        if (cat['id'] == null) {
                          _selectedCategoryId = null;
                        } else {
                          _selectedCategoryId = cat['id'];
                        }
                      });
                    },
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    showCheckmark: false,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          // 3. Grid
          Expanded(
            child: StreamBuilder<List<ItemModel>>(
              stream: dbService.getItemsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text("No items yet. Be the first to upload!"),
                  );
                }
                List<ItemModel> items = snapshot.data!;
                if (_selectedCategoryId != null) {
                  items = items
                      .where(
                        (item) => item.category['id'] == _selectedCategoryId,
                      )
                      .toList();
                }

                if (items.isEmpty) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.search_off,
                        size: 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "No items found in '${_getCategoryName(_selectedCategoryId)}'",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return ItemCard(item: items[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getCategoryName(String? id) {
    if (id == null) return "All";
    final cat = _categories.firstWhere(
      (c) => c['id'] == id,
      orElse: () => {'label': ''},
    );
    return cat['label'];
  }
}
