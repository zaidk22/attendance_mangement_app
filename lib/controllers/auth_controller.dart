// lib/controllers/auth_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _fs = FirestoreService();
  final storage = const FlutterSecureStorage();


  final Rxn<User> firebaseUser = Rxn<User>();
  final Rxn<AppUser> appUser = Rxn<AppUser>();
  final RxBool loading = false.obs;

  @override
  void onInit() {
    firebaseUser.bindStream(_auth.authStateChanges());
    ever(firebaseUser, _setAppUser);
    super.onInit();
  }

  Future<void> _setAppUser(User? u) async {
    if (u == null) {
      appUser.value = null;
      return;
    }
    final doc = await FirebaseFirestore.instance.collection('students').doc(u.uid).get();
    if (doc.exists) {
      appUser.value = AppUser.fromMap(doc.id, doc.data()!);
    } else {
      // default role: student (if no doc yet)
      final newUser = AppUser(
        uid: u.uid,
        name: u.displayName ?? u.email!.split('@').first,
        email: u.email ?? '',
        role: 'student',
        rollNo: null,
        department: null,
        createdAt: Timestamp.now(),
      );
      await _fs.createUserIfNotExists(newUser);
      appUser.value = newUser;
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      loading.value = true;
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
       await storage.write(key: 'uid', value: cred.user?.uid); 
      loading.value = false;
      return null;
    } on FirebaseAuthException catch (e) {
      loading.value = false;
      return e.message;
    }
  }
  Future<void> signOut()async {
 await   _auth.signOut();
  await storage.delete(key: 'uid');
 Get.offAllNamed('/login');
  }
  Future<String?> register(String name, String email, String password, String role) async {
    try {
      loading.value = true;
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final user = cred.user!;
      final appU = AppUser(
        uid: user.uid,
        name: name,
        email: email,
        role: role,
        rollNo: null,
        department: null,
        createdAt: Timestamp.now(),
      );
      await _fs.createUserIfNotExists(appU);
        await storage.write(key: 'uid', value: user.uid);
      loading.value = false;
      return null;
    } on FirebaseAuthException catch (e) {
      loading.value = false;
      return e.message;
    }
  }


}
