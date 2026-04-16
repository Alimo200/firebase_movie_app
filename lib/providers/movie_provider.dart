import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../api/api_client.dart';
import '../models/movie_model.dart';

class MovieProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Movie> trendingMovies = [];
  List<Movie> searchResults = [];
  bool isLoading = true;
  bool isSearching = false;

  MovieProvider() {
    fetchTrendingMoviesFromFirestore();
  }

  // جلب الأفلام من فايربيز، ولو مش موجودة نجيبها من API ونحفظها في فايربيز
  Future<void> fetchTrendingMoviesFromFirestore() async {
    isLoading = true;
    notifyListeners();

    try {
      // 1. بنحاول نقرأ من الفايربيز الأول
      QuerySnapshot snapshot = await _firestore.collection('trending_movies').get();
      
      if (snapshot.docs.isNotEmpty) {
        // لو لقينا داتا في الفايربيز، بنعرضها
        trendingMovies = snapshot.docs.map((doc) => Movie.fromJson(doc.data() as Map<String, dynamic>)).toList();
      } else {
        // 2. لو الفايربيز فاضي، نجيب من الـ API
        var response = await _apiClient.getData('/trending/movie/week');
        if (response.statusCode == 200) {
          final List results = response.data['results'];
          trendingMovies = results.map((m) => Movie.fromJson(m)).toList();
          
          // 3. نحفظ الداتا اللي جبناها في الفايربيز عشان المرة الجاية
          for (var movie in trendingMovies) {
            await _firestore.collection('trending_movies').doc(movie.id.toString()).set(movie.toJson());
          }
        }
      }
    } catch (e) {
      print("Error fetching trending: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  // البحث بيفضل مباشر من الـ API لأنه صعب جداً ومكلف يتعمل في الفايربيز
  Future<void> searchMovies(String query) async {
    if (query.isEmpty) {
      isSearching = false;
      searchResults.clear();
      notifyListeners();
      return;
    }

    isSearching = true;
    isLoading = true;
    notifyListeners();

    try {
      var response = await _apiClient.getData('/search/movie', queryParams: {'query': query});
      if (response.statusCode == 200) {
        final List results = response.data['results'];
        searchResults = results.map((m) => Movie.fromJson(m)).toList();
      }
    } catch (e) {
      print("Error searching: $e");
    }

    isLoading = false;
    notifyListeners();
  }
}