import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // 1. في التحديث الجديد بنستخدم الـ instance بدل الـ constructor
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  bool isLoggedIn = false;
  User? currentUser;
  
  // فلاج عشان نتأكد إننا عملنا تهيئة لجوجل مرة واحدة بس
  bool _isGoogleInit = false; 

  AuthProvider() {
    checkAuthStatus();
  }

  // التحقق من حالة الدخول
  Future<void> checkAuthStatus() async {
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        isLoggedIn = true;
        currentUser = user;
      } else {
        isLoggedIn = false;
        currentUser = null;
      }
      notifyListeners();
    });
  }

  // 2. دالة لتهيئة الفايربيز مع جوجل ساين ان ووضع الـ serverClientId
  Future<void> _initGoogleSignIn() async {
    if (!_isGoogleInit) {
      await _googleSignIn.initialize(
        serverClientId: "417419202381-ujjob13vabqpaansn4fkuschd63poibr.apps.googleusercontent.com",
      );
      _isGoogleInit = true;
    }
  }

  // إنشاء ملف لليوزر في Firestore
  Future<void> _createUserDocument(User user, String name) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final docSnap = await docRef.get();

    if (!docSnap.exists) {
      await docRef.set({
        'uid': user.uid,
        'email': user.email,
        'name': name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // تسجيل حساب جديد (Email & Password)
  Future<bool> register(String name, String email, String password) async {
    isLoading = true;
    notifyListeners();

    try {
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (userCred.user != null) {
        await _createUserDocument(userCred.user!, name);
        isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Register Error: $e"); // استخدام debugPrint هيحل تحذير الـ print
    }

    isLoading = false;
    notifyListeners();
    return false;
  }

  // تسجيل الدخول (Email & Password)
  Future<bool> login(String email, String password) async {
    isLoading = true;
    notifyListeners();

    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Login Error: $e");
    }

    isLoading = false;
    notifyListeners();
    return false;
  }

  // تسجيل الدخول بجوجل
  Future<bool> signInWithGoogle() async {
    isLoading = true;
    notifyListeners();

    try {
      // لازم نهيئ جوجل ساين ان الأول
      await _initGoogleSignIn();

      // 3. بنستخدم authenticate() بدل signIn()
      final GoogleSignInAccount? googleUser = await _googleSignIn.authenticate();
      
      if (googleUser == null) {
        isLoading = false;
        notifyListeners();
        return false; // اليوزر قفل النافذة
      }

      // 4. شلنا كلمة await لأنها مبقتش Future في الإصدار ده
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      
      // 5. الفايربيز دلوقتي محتاج idToken بس، فمش بنكتب accessToken
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      UserCredential userCred = await _auth.signInWithCredential(credential);

      if (userCred.user != null) {
        await _createUserDocument(userCred.user!, userCred.user!.displayName ?? 'Google User');
        isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
    }

    isLoading = false;
    notifyListeners();
    return false;
  }

  // تسجيل الخروج
  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
    isLoggedIn = false;
    currentUser = null;
    notifyListeners();
  }
}