import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import 'movie_details_screen.dart';
import 'favorites_screen.dart'; // هنكريتها الخطوة الجاية
import 'profile_screen.dart';   // هنكريتها الخطوة الجاية

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  

  // لستة الشاشات بتاعة الـ Bottom Navigation
  final List<Widget> _screens = [
    const HomeTab(),      // التاب الأساسي بتاع الأفلام
    const FavoritesScreen(), // تاب المفضلة
    const ProfileScreen(),   // تاب البروفايل
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1A1D29),
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.movie), label: "Movies"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Favorites"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

// =================================================================
// التاب الخاص بعرض الأفلام والبحث (Home Tab)
// =================================================================
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. العنوان وشريط البحث
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Explore",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (value) {
                    // بننادي على دالة البحث كل ما اليوزر يكتب حرف
                    movieProvider.searchMovies(value);
                  },
                  decoration: InputDecoration(
                    hintText: "Search for movies...",
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.search, color: Colors.redAccent),
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // 2. عنوان القسم (Trending أو Search Results)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              movieProvider.isSearching ? "Search Results" : "Trending This Week",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white70),
            ),
          ),
          const SizedBox(height: 10),

          // 3. شبكة الأفلام (Grid)
          Expanded(
            child: movieProvider.isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.redAccent))
                : (movieProvider.isSearching && movieProvider.searchResults.isEmpty)
                    ? const Center(child: Text("No movies found", style: TextStyle(color: Colors.grey)))
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // فيلمين في كل صف
                          childAspectRatio: 0.65, // نسبة الطول للعرض
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                        ),
                        // بنحدد هنعرض التريندنج ولا نتايج البحث
                        itemCount: movieProvider.isSearching 
                            ? movieProvider.searchResults.length 
                            : movieProvider.trendingMovies.length,
                        itemBuilder: (context, index) {
                          final movie = movieProvider.isSearching
                              ? movieProvider.searchResults[index]
                              : movieProvider.trendingMovies[index];
                          
                          return GestureDetector(
                            onTap: () {
                              // الانتقال لصفحة التفاصيل لما تدوس على الفيلم
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => MovieDetailsScreen(movie: movie)),
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  // صورة البوستر
                                  Image.network(
                                    movie.posterPath,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>  Container(color: Colors.grey),
                                  ),
                                  // تقييم الفيلم فوق على اليمين
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.7),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.star, color: Colors.amber, size: 16),
                                          const SizedBox(width: 4),
                                          Text(
                                            movie.voteAverage.toStringAsFixed(1),
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}