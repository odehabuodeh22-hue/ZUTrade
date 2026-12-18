import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/item_model.dart';
import 'notification_service.dart';
import 'performance_tracker.dart'; // <--- 1. استدعاء المتتبع

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =======================================================================
  // 1. Users Operations (عمليات المستخدمين)
  // =======================================================================

  Future<void> saveUser(UserModel user) {
    return FirebasePerformanceTracker.track(
      traceName: "db_save_user",
      functionToTrack: () => _db.collection('users').doc(user.userId).set(user.toMap()),
    );
  }

  Future<UserModel?> getUser(String uid) {
    return FirebasePerformanceTracker.track(
      traceName: "db_get_user",
      functionToTrack: () async {
        try {
          DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
          if (doc.exists) {
            return UserModel.fromMap(doc.data() as Map<String, dynamic>, uid);
          }
          return null;
        } catch (e) {
          print("Error getting user: $e");
          return null;
        }
      },
    );
  }

  // --- (Admin Only) ---
  // (Stream - لا يتم تغليفه بالمتتبع)
  Stream<List<UserModel>> getAllUsersStream() {
    return _db.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> toggleUserStatus(String userId, bool currentStatus) {
    return FirebasePerformanceTracker.track(
      traceName: "db_toggle_user_status",
      functionToTrack: () => _db.collection('users').doc(userId).update({
        'isActive': !currentStatus,
      }),
    );
  }

  Future<void> updateUserProfileImage(String uid, String imageUrl) {
    return FirebasePerformanceTracker.track(
      traceName: "db_update_user_profile_image",
      functionToTrack: () => _db.collection('users').doc(uid).update({'profileImage': imageUrl}),
    );
  }

  // =======================================================================
  // 2. Items Operations (عمليات العناصر/المنتجات)
  // =======================================================================

  Future<void> uploadItem(ItemModel item) {
    return FirebasePerformanceTracker.track(
      traceName: "db_upload_item",
      attributes: {
        'category': item.category['name'] ?? 'unknown',
        'is_digital': item.isDigital.toString(),
      },
      functionToTrack: () => _db.collection('items').add(item.toMap()),
    );
  }

  // (Stream - لا يتم تغليفه بالمتتبع)
  Stream<List<ItemModel>> getItemsStream() {
    return _db
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ItemModel.fromSnapshot(doc))
          .toList();
    });
  }

  // (Stream - لا يتم تغليفه بالمتتبع)
  Stream<ItemModel> getItemStream(String itemId) {
    return _db.collection('items').doc(itemId).snapshots().map((doc) {
      if (!doc.exists) throw Exception("Item deleted");
      return ItemModel.fromSnapshot(doc);
    });
  }

  Future<void> updateItem(String itemId, Map<String, dynamic> data) {
    return FirebasePerformanceTracker.track(
      traceName: "db_update_item",
      functionToTrack: () => _db.collection('items').doc(itemId).update(data),
    );
  }

  Future<void> deleteItem(String itemId) {
    return FirebasePerformanceTracker.track(
      traceName: "db_delete_item",
      functionToTrack: () => _db.collection('items').doc(itemId).delete(),
    );
  }

  // (Stream - لا يتم تغليفه بالمتتبع)
  Stream<List<ItemModel>> filterItems({String? categoryId, String? facultyId}) {
    Query query = _db.collection('items');
    if (categoryId != null) {
      query = query.where('category.id', isEqualTo: categoryId);
    }
    if (facultyId != null) {
      query = query.where('department.id', isEqualTo: facultyId);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ItemModel.fromSnapshot(doc)).toList();
    });
  }

  // =======================================================================
  // 3. Favorites Operations (عمليات المفضلة + الإشعارات)
  // =======================================================================

  Future<void> toggleFavorite(String userId, ItemModel item) {
    return FirebasePerformanceTracker.track(
      traceName: "db_toggle_favorite",
      attributes: {'item_id': item.itemId},
      functionToTrack: () async {
        final favRef = _db
            .collection('users')
            .doc(userId)
            .collection('favorites')
            .doc(item.itemId);
        final doc = await favRef.get();

        if (doc.exists) {
          // 1. إذا كان موجوداً -> إزالة من المفضلة
          await favRef.delete();
        } else {
          // 2. إذا لم يكن موجوداً -> إضافة للمفضلة
          await favRef.set({
            'title': item.title,
            'price': item.price,
            'imageUrl': item.images.isNotEmpty ? item.images.first : '',
            'facultyName': item.faculty['name'] ?? '',
            'addedAt': FieldValue.serverTimestamp(),
          });
          // 3. إرسال إشعار لصاحب العنصر
          final String sellerId = item.seller['id'];
          if (sellerId != userId) {
            final userDoc = await getUser(userId); // This call is already tracked
            final String likerName = userDoc?.fullName ?? "Someone";
            // This call is also tracked within NotificationService
            await NotificationService().sendNotification(
              recipientId: sellerId,
              title: "New Favorite! ❤️",
              body: "$likerName added '${item.title}' to their favorites.",
              type: 'favorite',
            );
          }
        }
      },
    );
  }

  // (Stream - لا يتم تغليفه بالمتتبع)
  Stream<List<ItemModel>> getFavoritesStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
          List<ItemModel> validItems = [];
          for (var doc in snapshot.docs) {
            final originalItemSnapshot =
                await _db.collection('items').doc(doc.id).get();
            if (!originalItemSnapshot.exists) {
              await doc.reference.delete();
            } else {
              final data = doc.data();
              double price = (data['price'] is num)
                  ? (data['price'] as num).toDouble()
                  : 0.0;
              String imgUrl = data['imageUrl']?.toString() ?? '';
              validItems.add(
                ItemModel(
                  itemId: doc.id,
                  title: data['title']?.toString() ?? 'Unknown',
                  description: '',
                  price: price,
                  images: imgUrl.isNotEmpty ? <String>[imgUrl] : <String>[],
                  isDigital: false,
                  category: {},
                  faculty: {'name': data['facultyName']?.toString() ?? ''},
                  major: {},
                  seller: {'id': 'unknown', 'name': 'Unknown'},
                  stats: {},
                  createdAt: DateTime.now(),
                ),
              );
            }
          }
          return validItems;
        });
  }
  
  // (Stream - لا يتم تغليفه بالمتتبع)
  Stream<bool> isItemFavorite(String userId, String itemId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(itemId)
        .snapshots()
        .map((doc) => doc.exists);
  }
}
