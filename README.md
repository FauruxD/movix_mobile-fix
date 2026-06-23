# Movix

Project streaming film dengan backend CodeIgniter 4 dan aplikasi Flutter Web.

## Struktur

```text
ci4/            Backend CI4, API, database migration, upload poster
movix_mobile/   Aplikasi Flutter Web
```

## Kebutuhan Sistem

- PHP 8.1 atau lebih baru. Direkomendasikan PHP 8.2.
- Composer 2.x.
- MySQL 8.x atau MariaDB yang kompatibel.
- Web server Apache/Nginx. Untuk Laragon, aktifkan Apache dan MySQL.
- PHP extension: `intl`, `mbstring`, `mysqli`, dan `fileinfo`.
- Flutter SDK dengan Dart 3.11 atau lebih baru.
- Browser Chrome/Edge untuk menjalankan Flutter Web.

Tidak perlu Android Studio, Android SDK, atau emulator karena aplikasi Flutter hanya ditargetkan untuk Web.

## Clone Dari Nol

```bash
git clone https://github.com/FauruxD/movix_mobile.git
cd movix_mobile
```

## Setup Backend CI4

1. Simpan project di folder web server, contoh Laragon:

```text
C:\laragon\www\pweb
```

Pastikan PHP CLI yang dipakai terminal adalah PHP dari Laragon versi 8.1+:

```bash
php -v
composer -V
```

2. Buat database MySQL:

```sql
CREATE DATABASE movix_db;
```

3. Masuk ke folder backend dan install dependency:

```bash
cd ci4
composer install
```

4. Buat atau edit file `.env`:

```env
CI_ENVIRONMENT = development

database.default.hostname = localhost
database.default.database = movix_db
database.default.username = root
database.default.password =
database.default.DBDriver = MySQLi
database.default.port = 3306
```

5. Jalankan migration:

```bash
php spark migrate
```

6. Pastikan backend bisa dibuka:

```text
http://localhost/pweb/ci4/public
```

## Setup Flutter Web

```bash
cd ../movix_mobile
flutter pub get
flutter run -d chrome
```

Default API URL:

- Flutter Web: `http://localhost/pweb/ci4/public`

Jika lokasi backend berbeda, jalankan Flutter dengan:

```bash
flutter run -d chrome --dart-define=MOVIX_API_BASE_URL=http://localhost/pweb/ci4/public
```

## Akun Admin

Buat akun admin langsung di database atau melalui fitur yang tersedia. Password disimpan plain text sesuai kebutuhan project ini.

## Catatan

- Data film berasal dari database lokal MySQL.
- Poster film disimpan di `ci4/public/uploads/posters`.
- Aplikasi Flutter hanya ditargetkan untuk Web.
- Archive.org diputar sebagai iframe embed.
