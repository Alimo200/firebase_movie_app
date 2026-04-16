import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/movie_model.dart';

class FavoritesProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Movie> _favorites = [];
  List<Movie> get favorites => _favorites;

  FavoritesProvider() {
    // بنراقب حالة الدخول عشان لو يوزر دخل نجيب المفضلة بتاعته
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _loadFavorites();
      } else {
        _favorites.clear();
        notifyListeners();
      }
    });
  }

  // 1. استرجاع الأفلام من Firestore لليوزر الحالي
  Future<void> _loadFavorites() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      _favorites = snapshot.docs.map((doc) => Movie.fromJson(doc.data())).toList();
      notifyListeners();
    } catch (e) {
      print("Error loading favorites from Firestore: $e");
    }
  }

  // 2. التبديل (إضافة أو إزالة) الفيلم من المفضلة في Firestore
  Future<void> toggleFavorite(Movie movie) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final isExist = _favorites.any((m) => m.id == movie.id);
    final docRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(movie.id.toString());

    if (isExist) {
      // إزالة من اللستة ومن فايربيز
      _favorites.removeWhere((m) => m.id == movie.id);
      await docRef.delete();
    } else {
      // إضافة للستة وللفايربيز
      _favorites.add(movie);
      await docRef.set(movie.toJson());
    }
    notifyListeners();
  }

  // 3. التحقق هل الفيلم ده في المفضلة
  bool isFavorite(int id) {
    return _favorites.any((m) => m.id == id);
  }
}