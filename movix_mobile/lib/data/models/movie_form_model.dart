import 'dart:typed_data';

class MovieFormData {
  const MovieFormData({
    required this.title,
    required this.description,
    required this.genre,
    required this.year,
    required this.videoPath,
    required this.posterPath,
    required this.rating,
    this.posterFileName,
    this.posterFileBytes,
  });

  final String title;
  final String description;
  final String genre;
  final int year;
  final String videoPath;
  final String posterPath;
  final double rating;
  final String? posterFileName;
  final Uint8List? posterFileBytes;

  bool get hasPosterFile =>
      posterFileBytes != null && posterFileBytes!.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'genre': genre,
      'year': year,
      'video_path': videoPath,
      'poster_path': posterPath,
      'rating': rating,
    };
  }
}

class UserFormData {
  const UserFormData({required this.email, required this.role, this.password});

  final String email;
  final String role;
  final String? password;

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'role': role,
      if (password != null && password!.isNotEmpty) 'password': password,
    };
  }
}
