import 'package:flutter/material.dart';
import 'home_tab.dart';
import 'search_screen.dart';
import 'upload_screen.dart';
import 'chats_list_screen.dart';
import 'profile_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  // لاحظ: أزلنا UploadScreen من هذه القائمة
  final List<Widget> _screens = [
    const HomeTab(),
    const SearchScreen(),
    // مكان الـ Upload فارغ لأننا لن نعرضه كتاب
    const SizedBox(),
    const ChatsListScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    // 2 هو رقم اندكس زر الـ Upload
    if (index == 2) {
      // بدلاً من تغيير التاب، نفتح صفحة جديدة (Modal)
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const UploadScreen()),
      );
    } else {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped, // استخدام الدالة الجديدة
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1E88E5),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Search"),
          // أيقونة الرفع
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline, size: 30),
            label: "Upload",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: "Chats",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
