# Movix Flutter Web

Aplikasi Flutter Web untuk Movix. Backend berada di folder `../ci4`.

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
