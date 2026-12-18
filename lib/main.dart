import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart'; // هذا الملف يتولد تلقائياً لما تربط فايربيس
// استدعاء السيرفسز اللي كتبناها
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/chat_service.dart';
import 'services/data_seeder.dart';

// import 'screens/auth_gate.dart'; // سننشئها لاحقاً (بوابة الدخول)

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة فايربيس (تأكد أنك عملت flutterfire configure)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // --- تشغيل كود تعبئة الداتا (شغله مرة واحدة ثم أطفئه) ---
  await DataSeeder().seedInitialData();
  // -----------------------------------------------------

  runApp(const ZuTrade());
}

class ZuTrade extends StatelessWidget {
  const ZuTrade({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider يجعل السيرفسز متاحة لكل التطبيق
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<DatabaseService>(create: (_) => DatabaseService()),
        Provider<ChatService>(create: (_) => ChatService()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ZuTrade',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          primaryColor: const Color(0xFF1E88E5), // نفس أزرق الفيديو
          scaffoldBackgroundColor: const Color(0xFFF5F5F5),
          useMaterial3: true,
        ),
        // هذه الصفحة هي التي تقرر: هل المستخدم مسجل دخول أم لا؟
        home: LoginScreen(),
      ),
    );
  }
}
