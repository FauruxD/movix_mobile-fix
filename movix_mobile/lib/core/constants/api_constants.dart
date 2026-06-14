class ApiConstants {
  const ApiConstants._();

  static const _baseUrlOverride = String.fromEnvironment('MOVIX_API_BASE_URL');

  static String get ci4BaseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    return 'http://localhost/pweb/ci4/public';
  }

  static const moviesEndpoint = '/api/movies';
  static const favoritesBox = 'movix_favorites';
  static const recentSearchesBox = 'movix_recent_searches';
  static const playbackBox = 'movix_playback_positions';

  static String posterUrl(String path) {
    final trimmed = path.trim().replaceAll('\\', '/');

    if (trimmed.isEmpty ||
        trimmed.startsWith('http') ||
        trimmed.startsWith('assets/')) {
      return trimmed;
    }

    final normalized = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;

    const uploadsPrefix = 'uploads/posters/';
    if (normalized.startsWith(uploadsPrefix)) {
      return '$ci4BaseUrl/$normalized';
    }

    final marker = '/$uploadsPrefix';
    final markerIndex = normalized.indexOf(marker);
    if (markerIndex >= 0) {
      return '$ci4BaseUrl/${normalized.substring(markerIndex + 1)}';
    }

    return '$ci4BaseUrl/$uploadsPrefix$normalized';
  }

  static String archiveEmbedUrl(String identifier) {
    if (identifier.startsWith('http')) return identifier;
    return 'https://archive.org/embed/$identifier';
  }

  static String archiveMetadataUrl(String identifier) {
    return 'https://archive.org/metadata/$identifier';
  }
}
