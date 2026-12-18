class UserModel {
  final String userId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final bool isVerified;
  final String profileImage;
  final String? fcmToken;
  final bool isAdmin;
  final bool isActive; // <--- هذا هو المتغير الناقص الذي يسبب الأخطاء

  UserModel({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.isVerified = false,
    this.profileImage = '',
    this.fcmToken,
    this.isAdmin = false,
    this.isActive = true, // <--- القيمة الافتراضية
  });

  // تحويل البيانات القادمة من Firestore إلى User Object
  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      userId: uid,
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      isVerified: data['isVerified'] ?? false,
      profileImage: data['profileImage'] ?? '',
      fcmToken: data['fcmToken'],
      isAdmin: data['isAdmin'] ?? false,
      isActive: data['isActive'] ?? true, // <--- قراءة الحالة من الداتا بيس
    );
  }

  // تحويل User Object إلى Map لإرسالها للـ Firestore
  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'isVerified': isVerified,
      'profileImage': profileImage,
      'fcmToken': fcmToken,
      'isAdmin': isAdmin,
      'isActive': isActive, // <--- حفظ الحالة
    };
  }
}
