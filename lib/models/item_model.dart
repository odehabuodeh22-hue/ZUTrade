import 'package:cloud_firestore/cloud_firestore.dart';

class ItemModel {
  final String itemId;
  final String title;
  final String description;
  final double price;
  final bool isDigital;

  final List<String> images; // روابط الصور
  final String? digitalFileUrl; // رابط ملف PDF إن وجد

  final Map<String, dynamic> category; // {id, name}
  final Map<String, dynamic> faculty; // {id, name} -> مخزن باسم department
  final Map<String, dynamic> major; // {id, name} -> التخصص (إضافة جديدة)

  final Map<String, dynamic> seller; // {id, name, avatar}
  final Map<String, dynamic> stats; // {views, favorites}

  final String status; // available | exchanged | sold
  final DateTime createdAt;

  ItemModel({
    required this.itemId,
    required this.title,
    required this.description,
    required this.price,
    this.isDigital = false,
    required this.images,
    this.digitalFileUrl,
    required this.category,
    required this.faculty,
    required this.major,
    required this.seller,
    required this.stats,
    this.status = 'available',
    required this.createdAt,
  });

  /// قراءة البيانات من Firestore
  factory ItemModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ItemModel(
      itemId: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      isDigital: data['isDigital'] ?? false,
      images: List<String>.from(data['images'] ?? []),
      digitalFileUrl: data['digitalFileUrl'],
      category: Map<String, dynamic>.from(data['category'] ?? {}),
      faculty: Map<String, dynamic>.from(data['department'] ?? {}),
      major: Map<String, dynamic>.from(data['major'] ?? {}),
      seller: Map<String, dynamic>.from(data['seller'] ?? {}),
      stats: Map<String, dynamic>.from(
        data['stats'] ?? {'views': 0, 'favorites': 0},
      ),
      status: data['status'] ?? 'available',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// تحويل الكائن إلى Map للحفظ في Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'isDigital': isDigital,
      'images': images,
      'digitalFileUrl': digitalFileUrl,
      'category': category,
      'department': faculty, // حسب الـ Schema
      'major': major,
      'seller': seller,
      'stats': stats,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
