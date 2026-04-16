class Movie {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final double voteAverage;
  final String releaseDate;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    // حل مشكلة الصور: بنشوف لو المفتاح snake_case موجود (API) ولا camelCase (Firestore)
    // لو جاية من الـ API بنضيف الـ Base URL، لو من الفاير ستور بنستخدمها زي ما هي لأنها متسيفة كاملة
    String pPath = 'https://via.placeholder.com/500x750?text=No+Poster';
    if (json['poster_path'] != null) {
      pPath = 'https://image.tmdb.org/t/p/w500${json['poster_path']}';
    } else if (json['posterPath'] != null) {
      pPath = json['posterPath'];
    }

    String bPath = 'https://via.placeholder.com/1280x720?text=No+Backdrop';
    if (json['backdrop_path'] != null) {
      bPath = 'https://image.tmdb.org/t/p/w1280${json['backdrop_path']}';
    } else if (json['backdropPath'] != null) {
      bPath = json['backdropPath'];
    }

    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'No Title',
      overview: json['overview'] ?? 'No overview available.',
      posterPath: pPath,
      backdropPath: bPath,
      // بنجرب نقرأ التقييم بالمسميين الممكنين
      voteAverage: (json['vote_average'] ?? json['voteAverage'] ?? 0).toDouble(),
      releaseDate: json['release_date'] ?? json['releaseDate'] ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'overview': overview,
    'posterPath': posterPath,
    'backdropPath': backdropPath,
    'voteAverage': voteAverage,
    'releaseDate': releaseDate,
  };
}