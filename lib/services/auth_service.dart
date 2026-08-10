import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserModel?> registerDriver({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String nationalId,
    required String vehicleType,
    required String vehiclePlate,
    required String licenseNumberDriver,
    required String licenseExpiryDriver,
    String? vehicleImageBase64,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;
      if (user == null) return null;

      UserModel newUser = UserModel(
        uid: user.uid,
        role: 'driver',
        status: 'new',
        createdAt: DateTime.now(),
        email: email,
        phone: phone,
        name: name,
        nationalId: nationalId,
        vehicleType: vehicleType,
        vehiclePlate: vehiclePlate,
        licenseNumberDriver: licenseNumberDriver,
        licenseExpiryDriver: licenseExpiryDriver,
        vehicleImage: vehicleImageBase64,
      );

      await _firestore.collection('users').doc(user.uid).set(newUser.toJson());
      return newUser;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('حدث خطأ غير متوقع: $e');
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      default:
        return 'حدث خطأ: ${e.message}';
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}