// lib/services/performance_tracker.dart

import 'package:firebase_performance/firebase_performance.dart';

class FirebasePerformanceTracker {

  // هذه الدالة المغلّفة هي قلب الحل
  // هي تستقبل أي دالة من نوع Future وتقوم بتتبعها
  static Future<T> track<T>({
    required String traceName, // اسم العملية الذي سيظهر في Firebase
    required Future<T> Function() functionToTrack, // الدالة الفعلية التي سيتم تنفيذها
    Map<String, String>? attributes, // سمات اختيارية للفلترة
  }) async {

    // 1. جهّز الـ Trace
    final Trace trace = FirebasePerformance.instance.newTrace(traceName);

    // أضف السمات إذا وجدت
    if (attributes != null) {
      attributes.forEach((key, value) {
        trace.putAttribute(key, value);
      });
    }

    try {
      // 2. ابدأ التتبع
      await trace.start();

      // 3. نفّذ الدالة الفعلية وانتظر نتيجتها
      final result = await functionToTrack();
      
      return result;

    } catch (e) {
      // في حالة حدوث خطأ، سجله وأعد إلقاءه
      trace.putAttribute("error", e.toString());
      rethrow;
    } finally {
      // 4. أوقف التتبع في كل الحالات (نجاح أو فشل)
      await trace.stop();
    }
  }
}
