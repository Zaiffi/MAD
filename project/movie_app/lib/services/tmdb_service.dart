import 'dart:convert';
import 'package:http/http.dart' as http;

class TmdbService {
  static const String _apiKey = '41b4b7b933f11ecbe20d6b8e44b55408';
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  static const String _imageBaseUrl = 'https://image.tmdb.org/t/p/w500';

  static const Map<String, int> _genreIds = {
    'Action': 28,
    'Comedy': 35,
    'Sci-Fi': 878,
    'Horror': 27,
    'Romance': 10749,
    'Drama': 18,
    'Animation': 16,
  };

  static String? buildPosterUrl(String? posterPath) {
    if (posterPath == null || posterPath.isEmpty) return null;
    return '$_imageBaseUrl$posterPath';
  }

  static Future<List>> fetchMovies({
    String category = 'All',
    String query = '',
  }) async {
    final cleanQuery = query.trim();
    Uri uri;

    if (cleanQuery.isNotEmpty) {
      uri = Uri.parse(
        '$_baseUrl/search/movie?api_key=$_apiKey&query=${Uri.encodeQueryComponent(cleanQuery)}',
      );
    } else if (category != 'All' && _genreIds.containsKey(category)) {
      final genreId = _genreIds[category]!;
      uri = Uri.parse(
        '$_baseUrl/discover/movie?api_key=$_apiKey&with_genres=$genreId&sort_by=popularity.desc',
      );
    } else {
      uri = Uri.parse(
        '$_baseUrl/movie/popular?api_key=$_apiKey',
      );
    }

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load movies from TMDB (${response.statusCode})');
    }

    final Map<String, dynamic> decoded =
    jsonDecode(response.body) as Map<String, dynamic>;
    final List<dynamic> results = (decoded['results'] as List<dynamic>?) ?? [];

    return results.map>((item) {
      final map = item as Map<String, dynamic>;
      final title = (map['title'] ?? map['original_title'] ?? 'Unknown Movie')
          .toString();
      final releaseDate = (map['release_date'] ?? '').toString();
      final year = releaseDate.length >= 4 ? releaseDate.substring(0, 4) : '2024';
      final rawRating = (map['vote_average'] as num?)?.toDouble() ?? 0.0;
      final rating = rawRating.toStringAsFixed(1);
      final overview = (map['overview'] ?? '').toString().trim();
      final posterUrl = buildPosterUrl(map['poster_path']?.toString()) ?? '';

      String genreLabel = category == 'All' ? 'Movie' : category;
      final List<dynamic>? genreIdsList = map['genre_ids'] as List<dynamic>?;
      if (category == 'All' && genreIdsList != null && genreIdsList.isNotEmpty) {
        final firstId = genreIdsList.first;
        final matchedEntry = _genreIds.entries.where((e) => e.value == firstId);
        if (matchedEntry.isNotEmpty) {
          genreLabel = matchedEntry.first.key;
        }
      }

      return {
        'id': (map['id'] ?? '').toString(),
        'title': title,
        'genre': genreLabel,
        'rating': rating,
        'year': year,
        'posterUrl': posterUrl,
        'synopsis': overview.isNotEmpty
            ? overview
            : 'No synopsis available for this title.',
      };
    }).toList();
  }
}