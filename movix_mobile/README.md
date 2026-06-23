# Movix Flutter Web

Aplikasi Flutter Web untuk Movix. Backend berada di folder `../ci4`.

## Kebutuhan

- Flutter SDK dengan Dart 3.11 atau lebih baru.
- Chrome/Edge untuk menjalankan target Web.
- Backend CI4 aktif di Laragon atau web server lain.
- Backend membutuhkan PHP 8.1+ dan MySQL.

Project ini hanya mendukung Flutter Web. Tidak perlu Android emulator.

## Jalankan

```bash
flutter pub get
flutter run -d chrome
```

Default API:

- Web: `http://localhost/pweb/ci4/public`

Override API:

```bash
flutter run -d chrome --dart-define=MOVIX_API_BASE_URL=http://localhost/pweb/ci4/public
```
