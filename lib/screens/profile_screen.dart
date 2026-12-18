import 'dart:io'; // Required for File
import 'package:cached_network_image/cached_network_image.dart'; // Required for network image
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/file_service.dart'; // Required for file operations
import '../models/item_model.dart';
import '../models/user_model.dart';
import '../widgets/item_card.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'admin_dashboard_screen.dart';

class ProfileScreen extends StatefulWidget {
  // <-- Changed to StatefulWidget
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // <-- Created State
  bool _isUploading = false;

  // --- (NEW FUNCTION) ---
  Future<void> _changeProfilePicture() async {
    final fileService = FileService();
    final dbService = Provider.of<DatabaseService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;

    if (user == null) return;

    // 1. Pick Image
    File? imageFile = await fileService.pickImage();
    if (imageFile == null) return; // User cancelled the picker

    setState(() => _isUploading = true);

    try {
      // 2. Upload to Storage
      String downloadUrl = await fileService.uploadFile(
        imageFile,
        folderPath: 'profile_images', // Use a dedicated folder
      );

      // 3. Update Firestore
      await dbService.updateUserProfileImage(user.uid, downloadUrl);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile picture updated!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Failed to upload: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final dbService = Provider.of<DatabaseService>(
      context,
      listen: false,
    ); // listen: false is fine here
    final user = authService.currentUser;

    if (user == null) return const LoginScreen();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("My Profile"),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: "Edit Profile",
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              tooltip: "Logout",
              onPressed: () async {
                await authService.logOut();
                if (context.mounted) {
                  Navigator.of(context, rootNavigator: true).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                }
              },
            ),
          ],
        ),
        body: Column(
          children: [
            const SizedBox(height: 20),
            FutureBuilder<UserModel?>(
              future: dbService.getUser(user.uid),
              builder: (context, snapshot) {
                String displayName = user.email!.split('@')[0];
                String profileImageUrl = '';
                bool isAdmin = false;

                if (snapshot.connectionState == ConnectionState.done) {
                  if (snapshot.hasData && snapshot.data != null) {
                    displayName = snapshot.data!.fullName;
                    isAdmin = snapshot.data!.isAdmin;
                    profileImageUrl = snapshot.data!.profileImage; // Get URL
                  }
                }

                return Column(
                  children: [
                    // --- (MODIFIED: Profile Picture Display and Upload) ---
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 50, // Increased radius a bit
                          backgroundColor: Colors.blue.shade100,
                          // Show network image if URL exists, otherwise show placeholder
                          backgroundImage: profileImageUrl.isNotEmpty
                              ? CachedNetworkImageProvider(profileImageUrl)
                              : null,
                          // If there is no image, show the initial
                          child: (profileImageUrl.isEmpty && !_isUploading)
                              ? Text(
                                  displayName.isNotEmpty
                                      ? displayName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    fontSize: 40,
                                    color: Colors.blue,
                                  ),
                                )
                              : null,
                        ),
                        // Loading indicator during upload
                        if (_isUploading)
                          const Positioned.fill(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        // Edit button
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.black54,
                            child: IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 18,
                              ),
                              onPressed: _isUploading
                                  ? null
                                  : _changeProfilePicture,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user.email!,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    if (isAdmin)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                          ),
                          icon: const Icon(Icons.admin_panel_settings),
                          label: const Text("Admin Dashboard"),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminDashboardScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            const TabBar(
              labelColor: Color(0xFF1E88E5),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Color(0xFF1E88E5),
              tabs: [
                Tab(text: "My Items"),
                Tab(text: "Favorites"),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildMyItemsList(dbService, user.uid),
                  _buildFavoritesList(dbService, user.uid),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ... (The rest of the widgets _buildMyItemsList and _buildFavoritesList remain the same)
  Widget _buildMyItemsList(DatabaseService db, String uid) {
    return StreamBuilder<List<ItemModel>>(
      stream: db.getItemsStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        // تصفية العناصر التي يملكها المستخدم الحالي
        final myItems = snapshot.data!
            .where((item) => item.seller['id'] == uid)
            .toList();
        if (myItems.isEmpty) {
          return const Center(child: Text("You haven't posted anything yet."));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: myItems.length,
          itemBuilder: (context, index) => ItemCard(item: myItems[index]),
        );
      },
    );
  }

  Widget _buildFavoritesList(DatabaseService db, String uid) {
    return StreamBuilder<List<ItemModel>>(
      stream: db.getFavoritesStream(uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final favItems = snapshot.data ?? [];
        if (favItems.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 60, color: Colors.grey),
                SizedBox(height: 10),
                Text("No favorites yet.", style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: favItems.length,
          itemBuilder: (context, index) {
            return ItemCard(item: favItems[index]);
          },
        );
      },
    );
  }
}
