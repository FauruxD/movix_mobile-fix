import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/api_constants.dart';
import '../../core/services/archive_video_service.dart';
import '../../core/services/hive_service.dart';
import '../../core/services/secure_storage_service.dart';
import '../../data/datasources/admin_remote_datasource.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/movie_remote_datasource.dart';
import '../../data/models/admin_stats_model.dart';
import '../../data/models/admin_user_model.dart';
import '../../data/models/auth_session_model.dart';
import '../../data/models/genre_model.dart';
import '../../data/models/movie_form_model.dart';
import '../../data/models/movie_model.dart';
import '../../data/models/video_source_model.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/movie_repository.dart';

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return const SecureStorageService();
});

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.ci4BaseUrl,
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 12),
      headers: {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await ref.read(secureStorageProvider).readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ),
  );

  return dio;
});

final archiveDioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
    ),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    remoteDataSource: AuthRemoteDataSource(ref.watch(dioProvider)),
    secureStorage: ref.watch(secureStorageProvider),
  );
});

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    final session = await ref.read(authRepositoryProvider).restoreSession();
    if (session == null) return const AuthState.guest();
    return AuthState.authenticated(session);
  }

  Future<bool> login({
    required String email,
    required String password,
    required bool isAdmin,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password, isAdmin: isAdmin);
      return AuthState.authenticated(session);
    });
    return state.hasValue && state.value?.isAuthenticated == true;
  }

  Future<bool> register({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(authRepositoryProvider)
          .register(
            email: email,
            password: password,
            confirmPassword: confirmPassword,
          );
      return const AuthState.guest(
        message: 'Pendaftaran berhasil. Silakan login.',
      );
    });
    state = result;
    return result.hasValue;
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(AuthState.guest());
  }
}

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  return MovieRepository(
    remoteDataSource: MovieRemoteDataSource(ref.watch(dioProvider)),
  );
});

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(AdminRemoteDataSource(ref.watch(dioProvider)));
});

final archiveVideoServiceProvider = Provider<ArchiveVideoService>((ref) {
  return ArchiveVideoService(ref.watch(archiveDioProvider));
});

final moviesProvider = FutureProvider<List<Movie>>((ref) {
  return ref.watch(movieRepositoryProvider).getAllMovies();
});

final pagedMoviesProvider = FutureProvider.family<List<Movie>, int>((
  ref,
  page,
) {
  return ref.watch(movieRepositoryProvider).getMovies(page: page, limit: 8);
});

final movieDetailProvider = FutureProvider.family<Movie?, String>((ref, id) {
  return ref.watch(movieRepositoryProvider).getMovieById(id);
});

final relatedMoviesProvider = FutureProvider.family<List<Movie>, Movie>((
  ref,
  movie,
) {
  return ref.watch(movieRepositoryProvider).relatedMovies(movie);
});

final searchMoviesProvider = FutureProvider.family<List<Movie>, String>((
  ref,
  query,
) {
  return ref.watch(movieRepositoryProvider).searchMovies(query);
});

final genresProvider = FutureProvider<List<MovieGenre>>((ref) {
  return ref.watch(movieRepositoryProvider).genres();
});

final genreMoviesProvider = FutureProvider.family<List<Movie>, String>((
  ref,
  slug,
) {
  return ref.watch(movieRepositoryProvider).byGenre(slug);
});

final adminStatsProvider = FutureProvider<AdminStats>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(adminRepositoryProvider).stats();
});

final adminMoviesProvider = FutureProvider<List<Movie>>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(adminRepositoryProvider).movies();
});

final adminUsersProvider = FutureProvider<List<AdminUser>>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(adminRepositoryProvider).users();
});

final adminActionsProvider =
    AsyncNotifierProvider<AdminActionsController, void>(
      AdminActionsController.new,
    );

class AdminActionsController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> createMovie(MovieFormData form) async {
    await _run(() => ref.read(adminRepositoryProvider).createMovie(form));
  }

  Future<void> updateMovie(String id, MovieFormData form) async {
    await _run(() => ref.read(adminRepositoryProvider).updateMovie(id, form));
  }

  Future<void> deleteMovie(String id) async {
    await _run(() => ref.read(adminRepositoryProvider).deleteMovie(id));
  }

  Future<void> createUser(UserFormData form) async {
    await _run(() => ref.read(adminRepositoryProvider).createUser(form));
  }

  Future<void> updateUser(int id, UserFormData form) async {
    await _run(() => ref.read(adminRepositoryProvider).updateUser(id, form));
  }

  Future<void> deleteUser(int id) async {
    await _run(() => ref.read(adminRepositoryProvider).deleteUser(id));
  }

  Future<void> _run(Future<Object?> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await action();
      ref
        ..invalidate(adminStatsProvider)
        ..invalidate(adminMoviesProvider)
        ..invalidate(adminUsersProvider)
        ..invalidate(moviesProvider);
    });
  }
}

final videoSourceProvider = FutureProvider.family<VideoSource, Movie>((
  ref,
  movie,
) {
  return ref.watch(archiveVideoServiceProvider).resolve(movie);
});

final favoriteProvider = NotifierProvider<FavoriteNotifier, Set<String>>(
  FavoriteNotifier.new,
);

class FavoriteNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() =>
      HiveService.favorites.keys.map((key) => key.toString()).toSet();

  List<Movie> get favoriteMovies => HiveService.favoriteMovies();

  bool isFavorite(String id) => state.contains(id);

  Future<void> toggle(Movie movie) async {
    if (state.contains(movie.id)) {
      await HiveService.favorites.delete(movie.id);
      state = {...state}..remove(movie.id);
    } else {
      await HiveService.favorites.put(movie.id, movie.toJson());
      state = {...state, movie.id};
    }
  }
}

final favoriteMoviesProvider = Provider<List<Movie>>((ref) {
  ref.watch(favoriteProvider);
  return ref.read(favoriteProvider.notifier).favoriteMovies;
});

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
      RecentSearchesNotifier.new,
    );

class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => HiveService.recentSearches.values
      .toList(growable: false)
      .reversed
      .toList();

  Future<void> add(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final existing = state
        .where((item) => item.toLowerCase() != trimmed.toLowerCase())
        .toList();
    final next = [trimmed, ...existing].take(6).toList(growable: false);
    await HiveService.recentSearches.clear();
    for (final item in next.reversed) {
      await HiveService.recentSearches.add(item);
    }
    state = next;
  }

  Future<void> clear() async {
    await HiveService.recentSearches.clear();
    state = const [];
  }
}

final playbackPositionProvider =
    NotifierProvider<PlaybackPositionNotifier, Map<String, Duration>>(
      PlaybackPositionNotifier.new,
    );

class PlaybackPositionNotifier extends Notifier<Map<String, Duration>> {
  @override
  Map<String, Duration> build() {
    return HiveService.playback.toMap().map(
      (key, value) => MapEntry(key.toString(), Duration(milliseconds: value)),
    );
  }

  Duration positionFor(String movieId) => state[movieId] ?? Duration.zero;

  Future<void> save(String movieId, Duration position) async {
    await HiveService.playback.put(movieId, position.inMilliseconds);
    state = {...state, movieId: position};
  }
}
