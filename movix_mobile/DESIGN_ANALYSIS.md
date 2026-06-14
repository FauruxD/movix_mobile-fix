# Movix CI4 to Flutter Design Analysis

## Komponen Visual Website CI4

- Warna utama: background hitam `#000000`, panel/card gelap `#1A1A1A`, navbar `#0A0E14`, aksen kuning-oranye `#F39C12` dan `#FFD43B`, teks muted `#8899AA`.
- Typography: gaya Segoe UI/Poppins, judul tebal, body kecil-menengah, label genre/rating kecil dengan berat sedang.
- Navbar: brand `MOVIX` berwarna kuning, link `Film`, `Genre`, `Favorit`, search pill gelap, avatar bulat kecil dengan badge merah.
- Movie card: poster rasio 2:3, radius kecil, rating badge kuning di kiri atas, info title/genre/tahun di area card gelap.
- Banner/hero: gambar lebar dengan overlay gradient hitam di bawah, title dan genre menempel pada gambar, tombol `Watch Now` kuning.
- Genre card: gambar lebar di atas, body gelap, nama genre besar, deskripsi muted, jumlah film, arrow kanan.
- Auth page: background gradient hitam ke biru gelap, panel tengah `rgba(26,26,27,.95)`, input biru-abu gelap, tombol oranye, link merah.
- Admin page: header hitam, title kuning, button beranda kuning, stat card gelap dengan border, segmented tabs, tabel gelap, dialog tambah film hitam.

## Mapping Halaman CI4 ke Flutter

- `home/dashboard.php` -> `HomePage`: koleksi film, trending banner, semua film, new releases, category chip, infinite scroll.
- `home/detail.php` -> `DetailMoviePage`: backdrop/poster-adapted hero, rating, genre, title, sinopsis, play button, related movies.
- `home/watch.php` -> `PlayerPage`: Archive.org diputar lewat iframe embed Web, sedangkan MP4 langsung diputar lewat elemen HTML video Web dengan resume playback.
- `favorite/index.php` -> `FavoritesPage`: grid favorite dari Hive dan rekomendasi film lain.
- `genre/index.php` -> `GenrePage`: genre card besar sesuai screenshot mobile.
- `genre/genre_movies.php` -> `GenreMoviesPage`: back link dan grid 3 kolom compact.
- `auth/login.php` -> `LoginPage`: tab User/Admin, email/password, remember, forgot, register link.
- `auth/register.php` -> `RegisterPage`: email, password, confirm password, login link.
- `admin/kelolafilm.php` dan `admin/kelolauser.php` -> `AdminDashboardPage`: stat card, tab kelola film/user, table, dialog tambah film.

## API dan Data

- Model Flutter mengikuti tabel CI4 `films`: `id`, `title`, `genre`, `year`, `video_path`, `poster_path`, `rating`, `description`, `created_at`.
- `MovieRemoteDataSource` memakai Dio dan disiapkan untuk endpoint JSON `/api/movies`.
- Jika endpoint belum tersedia, `MovieRepository` fallback ke mock data dari aset CI4 agar desain dapat langsung diuji.
- `ArchiveVideoService` menyelesaikan sumber video menjadi Archive.org embed atau MP4 langsung tanpa dependency player native.
- Favorite, recent search, dan resume playback disimpan lokal menggunakan Hive.
