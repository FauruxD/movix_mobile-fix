import 'package:dio/dio.dart';

import '../models/admin_stats_model.dart';
import '../models/admin_user_model.dart';
import '../models/movie_form_model.dart';
import '../models/movie_model.dart';

class AdminRemoteDataSource {
  AdminRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AdminStats> fetchStats() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/admin/stats');
    return AdminStats.fromJson(response.data ?? const {});
  }

  Future<List<Movie>> fetchMovies() async {
    final response = await _dio.get<List<dynamic>>(
      '/api/admin/movies',
      queryParameters: {'limit': 100},
    );

    return (response.data ?? const [])
        .whereType<Map>()
        .map((item) => Movie.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  Future<Movie> createMovie(MovieFormData form) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/admin/movies',
      data: await _movieRequestData(form),
    );

    return Movie.fromJson(response.data ?? const {});
  }

  Future<Movie> updateMovie(String id, MovieFormData form) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/admin/movies/$id',
      data: await _movieRequestData(form),
      queryParameters: {'_method': 'PUT'},
    );

    return Movie.fromJson(response.data ?? const {});
  }

  Future<void> deleteMovie(String id) async {
    await _dio.delete<void>('/api/admin/movies/$id');
  }

  Future<List<AdminUser>> fetchUsers() async {
    final response = await _dio.get<List<dynamic>>('/api/admin/users');

    return (response.data ?? const [])
        .whereType<Map>()
        .map((item) => AdminUser.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  Future<AdminUser> createUser(UserFormData form) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/admin/users',
      data: form.toJson(),
    );

    return AdminUser.fromJson(response.data ?? const {});
  }

  Future<AdminUser> updateUser(int id, UserFormData form) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/admin/users/$id',
      data: form.toJson(),
    );

    return AdminUser.fromJson(response.data ?? const {});
  }

  Future<void> deleteUser(int id) async {
    await _dio.delete<void>('/api/admin/users/$id');
  }

  Future<Object> _movieRequestData(MovieFormData form) async {
    if (!form.hasPosterFile) {
      return form.toJson();
    }

    final data = FormData.fromMap(form.toJson());
    final fileName = form.posterFileName ?? form.posterPath;
    final bytes = form.posterFileBytes;

    if (bytes != null && bytes.isNotEmpty) {
      data.files.add(
        MapEntry('poster', MultipartFile.fromBytes(bytes, filename: fileName)),
      );
    }

    return data;
  }
}
