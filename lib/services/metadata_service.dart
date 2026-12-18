import 'package:cloud_firestore/cloud_firestore.dart';

class MetadataService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // جلب قائمة الكليات (Faculties)
  // نتوقع أن الـ document اسمه 'faculties_list' ويحتوي على array اسمه 'list'
  Future<List<Map<String, dynamic>>> getFaculties() async {
    try {
      DocumentSnapshot doc = await _db
          .collection('metadata')
          .doc('faculties_list')
          .get();
      if (doc.exists) {
        List<dynamic> data = doc.get('list');
        return List<Map<String, dynamic>>.from(data);
      }
      return [];
    } catch (e) {
      print("Error fetching faculties: $e");
      // في حال الفشل، نرجع قائمة احتياطية (Fallback)
      return [
        {'id': '1', 'name': 'IT'},
        {'id': '2', 'name': 'Engineering'},
      ];
    }
  }

  // جلب التصنيفات (Categories)
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      DocumentSnapshot doc = await _db
          .collection('metadata')
          .doc('categories_list')
          .get();
      if (doc.exists) {
        List<dynamic> data = doc.get('list');
        return List<Map<String, dynamic>>.from(data);
      }
      return [];
    } catch (e) {
      return [
        {'id': '1', 'name': 'Books'},
        {'id': '2', 'name': 'Summaries'},
        {'id': '3', 'name': 'Tools'},
      ];
    }
  }
}
