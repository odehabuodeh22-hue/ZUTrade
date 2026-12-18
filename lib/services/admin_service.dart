import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';

class AdminService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // البحث المتقدم الشامل
  Stream<List<ItemModel>> searchItems({
    String? query, // نص البحث
    String? categoryId, // فلتر التصنيف
    String? facultyId, // فلتر الكلية
    String? majorId, // فلتر التخصص
  }) {
    // 1. نجلب البيانات مرتبة حسب الأحدث
    Query ref = _db.collection('items').orderBy('createdAt', descending: true);

    return ref.snapshots().map((snap) {
      // 2. تحويل البيانات إلى موديلات
      var items = snap.docs.map((doc) => ItemModel.fromSnapshot(doc)).toList();

      // 3. تطبيق الفلاتر "داخل التطبيق" لضمان الدقة

      // أ) فلترة البحث النصي (بالعنوان)
      if (query != null && query.isNotEmpty) {
        items = items
            .where(
              (item) => item.title.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }

      // ب) فلترة التصنيف (Books, Summaries...)
      if (categoryId != null) {
        items = items
            .where((item) => item.category['id'] == categoryId)
            .toList();
      }

      // ج) فلترة الكلية
      if (facultyId != null) {
        // نستخدم item.faculty['id']
        items = items.where((item) => item.faculty['id'] == facultyId).toList();
      }

      // د) فلترة التخصص (يعتمد على اختيار الكلية)
      if (majorId != null) {
        items = items.where((item) => item.major['id'] == majorId).toList();
      }

      return items;
    });
  }
}
