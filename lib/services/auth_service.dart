import 'package:firebase_auth/firebase_auth.dart';
import 'database_service.dart';
import '../models/user_model.dart';
import 'performance_tracker.dart'; // <--- استدعاء المتتبع

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _dbService = DatabaseService();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    return FirebasePerformanceTracker.track(
      traceName: "auth_signup",
      attributes: {'email_domain': email.split('@').last},
      functionToTrack: () async {
        try {
          if (!email.endsWith('@zu.edu.jo')) {
            return 'Please use your university email (@zu.edu.jo)';
          }
          UserCredential result = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          UserModel newUser = UserModel(
            userId: result.user!.uid,
            fullName: fullName,
            email: email,
            phoneNumber: phone,
            isVerified: false,
            isActive: true,
          );
          // dbService.saveUser is already tracked inside its own class
          await _dbService.saveUser(newUser);
          await result.user!.sendEmailVerification();
          return null;
        } on FirebaseAuthException catch (e) {
          return e.message;
        } catch (e) {
          return 'An error occurred.';
        }
      },
    );
  }

  Future<String?> logIn(String email, String password) async {
    return FirebasePerformanceTracker.track(
      traceName: "auth_login",
      functionToTrack: () async {
        try {
          UserCredential result = await _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
          final userDoc = await _dbService.getUser(result.user!.uid);
          if (userDoc != null && !userDoc.isActive) {
            await _auth.signOut();
            return 'Your account has been suspended by Admin.';
          }
          return null;
        } on FirebaseAuthException catch (e) {
          return e.message;
        }
      },
    );
  }

  Future<void> logOut() async {
    return FirebasePerformanceTracker.track(
      traceName: "auth_logout",
      functionToTrack: () => _auth.signOut(),
    );
  }

  Future<void> resetPassword(String email) async {
    return FirebasePerformanceTracker.track(
      traceName: "auth_reset_password",
      functionToTrack: () => _auth.sendPasswordResetEmail(email: email),
    );
  }
}
