import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie_model.dart';
import '../providers/favorites_provider.dart';

class MovieDetailsScreen extends StatelessWidget {
  final Movie movie;
  const MovieDetailsScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: CustomScrollView(
        slivers: [
          // الجزء العلوي (صورة الفيلم الكبيرة)
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            backgroundColor: const Color(0xFF0F111A),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                movie.backdropPath, // الصورة العريضة للفيلم
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>  Container(color: Colors.grey),
              ),
            ),
          ),
          
          // الجزء السفلي (التفاصيل)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // العنوان وزرار المفضلة
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          movie.title,
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      // زرار المفضلة (Consumer عشان يتحدث لوحده)
                      Consumer<FavoritesProvider>(
                        builder: (context, favoritesProvider, child) {
                          final isFav = favoritesProvider.isFavorite(movie.id);
                          return IconButton(
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: Colors.redAccent,
                              size: 32,
                            ),
                            onPressed: () {
                              favoritesProvider.toggleFavorite(movie);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isFav ? "Removed from Favorites" : "Added to Favorites"),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  
                  // تاريخ الإصدار والتقييم
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.grey, size: 18),
                      const SizedBox(width: 5),
                      Text(movie.releaseDate, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                      const SizedBox(width: 20),
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 5),
                      Text(
                        "${movie.voteAverage.toStringAsFixed(1)} / 10",
                        style: const TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  
                  // قصة الفيلم (Overview)
                  const Text("Overview", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 10),
                  Text(
                    movie.overview,
                    style: const TextStyle(fontSize: 16, color: Colors.white70, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}