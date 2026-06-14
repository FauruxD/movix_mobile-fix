import 'package:hive/hive.dart';

import '../../data/models/movie_model.dart';
import '../constants/api_constants.dart';

class HiveService {
  const HiveService._();

  static Future<void> init() async {
    Hive.init(null, backendPreference: HiveStorageBackendPreference.native);
    await Future.wait([
      Hive.openBox<Map>(ApiConstants.favoritesBox),
      Hive.openBox<String>(ApiConstants.recentSearchesBox),
      Hive.openBox<int>(ApiConstants.playbackBox),
    ]);
  }

  static Box<Map> get favorites => Hive.box<Map>(ApiConstants.favoritesBox);
  static Box<String> get recentSearches =>
      Hive.box<String>(ApiConstants.recentSearchesBox);
  static Box<int> get playback => Hive.box<int>(ApiConstants.playbackBox);

  static List<Movie> favoriteMovies() {
    return favorites.values
        .map((value) => Movie.fromJson(Map<String, dynamic>.from(value)))
        .toList(growable: false);
  }
}
