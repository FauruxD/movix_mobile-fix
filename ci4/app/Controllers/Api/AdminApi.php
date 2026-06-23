<?php

namespace App\Controllers\Api;

use App\Libraries\ApiAuthContext;
use App\Models\FilmModel;
use App\Models\UserModel;

class AdminApi extends BaseApiController
{
    private FilmModel $filmModel;
    private UserModel $userModel;
    private ?string $posterUploadError = null;

    public function __construct()
    {
        $this->filmModel = new FilmModel();
        $this->userModel = new UserModel();
    }

    public function stats()
    {
        return $this->ok([
            'total_films' => $this->filmModel->countAllResults(),
            'total_users' => $this->userModel->countAllResults(),
        ]);
    }

    public function movies()
    {
        $page = max(1, (int) ($this->request->getGet('page') ?? 1));
        $limit = min(100, max(1, (int) ($this->request->getGet('limit') ?? 50)));
        $movies = $this->filmModel
            ->orderBy('created_at', 'DESC')
            ->paginate($limit, 'default', $page);

        return $this->ok(array_map(fn ($movie) => $this->moviePayload($movie), $movies));
    }

    public function createMovie()
    {
        $body = $this->jsonBody();
        $payload = $this->movieInput($body);
        $errors = $this->validateMoviePayload($payload);

        if (!empty($errors)) {
            return $this->failMessage('Validasi film gagal.', 422, $errors);
        }

        $poster = $this->storePoster('poster');
        if ($this->posterUploadError !== null) {
            return $this->failMessage('Upload poster gagal.', 422, [
                'poster' => $this->posterUploadError,
            ]);
        }

        $payload['poster_path'] = $poster ?? $this->normalizePosterPath($payload['poster_path']);
        $posterError = $this->validatePosterPath($payload['poster_path']);
        if ($posterError !== null) {
            return $this->failMessage('Validasi film gagal.', 422, [
                'poster_path' => $posterError,
            ]);
        }
        $payload['created_at'] = date('Y-m-d H:i:s');

        $id = $this->filmModel->skipValidation(true)->insert($payload, true);

        if (!$id) {
            return $this->failMessage('Film gagal ditambahkan.', 500, $this->filmModel->errors());
        }

        return $this->ok($this->moviePayload($this->filmModel->find($id)), 201);
    }

    public function updateMovie($id)
    {
        $movie = $this->filmModel->find($id);

        if (!$movie) {
            return $this->failMessage('Film tidak ditemukan.', 404);
        }

        $body = array_merge($movie, $this->jsonBody());
        $payload = $this->movieInput($body);
        $errors = $this->validateMoviePayload($payload);

        if (!empty($errors)) {
            return $this->failMessage('Validasi film gagal.', 422, $errors);
        }

        $poster = $this->storePoster('poster');
        if ($this->posterUploadError !== null) {
            return $this->failMessage('Upload poster gagal.', 422, [
                'poster' => $this->posterUploadError,
            ]);
        }

        if ($poster !== null) {
            $payload['poster_path'] = $poster;
            $this->deletePosterFile((string) ($movie['poster_path'] ?? ''));
        } else {
            $payload['poster_path'] = $this->normalizePosterPath($payload['poster_path']);
        }

        $posterError = $this->validatePosterPath($payload['poster_path']);
        if ($posterError !== null) {
            return $this->failMessage('Validasi film gagal.', 422, [
                'poster_path' => $posterError,
            ]);
        }

        if (!$this->filmModel->skipValidation(true)->update($id, $payload)) {
            return $this->failMessage('Film gagal diperbarui.', 500, $this->filmModel->errors());
        }

        return $this->ok($this->moviePayload($this->filmModel->find($id)));
    }

    public function deleteMovie($id)
    {
        $movie = $this->filmModel->find($id);

        if (!$movie) {
            return $this->failMessage('Film tidak ditemukan.', 404);
        }

        if (!$this->filmModel->delete($id)) {
            return $this->failMessage('Film gagal dihapus.', 500);
        }

        $this->deletePosterFile((string) ($movie['poster_path'] ?? ''));

        return $this->ok(['message' => 'Film berhasil dihapus.']);
    }

    public function users()
    {
        $users = $this->userModel
            ->select('id,email,role,created_at')
            ->orderBy('created_at', 'DESC')
            ->findAll();

        return $this->ok($users);
    }

    public function createUser()
    {
        $body = $this->jsonBody();
        $email = trim((string) ($body['email'] ?? ''));
        $password = (string) ($body['password'] ?? '');
        $role = (string) ($body['role'] ?? 'User');

        $errors = $this->validateUserPayload($email, $role);
        if (strlen($password) < 6) {
            $errors['password'] = 'Password minimal 6 karakter.';
        }

        if ($this->userModel->where('email', $email)->first()) {
            $errors['email'] = 'Email sudah digunakan.';
        }

        if (!empty($errors)) {
            return $this->failMessage('Validasi user gagal.', 422, $errors);
        }

        $id = $this->userModel->skipValidation(true)->insert([
            'email' => $email,
            'password' => $password,
            'role' => $role,
            'created_at' => date('Y-m-d H:i:s'),
        ], true);

        if (!$id) {
            return $this->failMessage('User gagal ditambahkan.', 500, $this->userModel->errors());
        }

        return $this->ok($this->safeUser($this->userModel->find($id)), 201);
    }

    public function updateUser($id)
    {
        $user = $this->userModel->find($id);

        if (!$user) {
            return $this->failMessage('User tidak ditemukan.', 404);
        }

        $body = $this->jsonBody();
        $email = trim((string) ($body['email'] ?? $user['email']));
        $role = (string) ($body['role'] ?? $user['role']);
        $password = (string) ($body['password'] ?? '');

        $errors = $this->validateUserPayload($email, $role);
        $existing = $this->userModel->where('email', $email)->where('id !=', $id)->first();

        if ($existing) {
            $errors['email'] = 'Email sudah digunakan.';
        }

        if ($password !== '' && strlen($password) < 6) {
            $errors['password'] = 'Password minimal 6 karakter.';
        }

        if (!empty($errors)) {
            return $this->failMessage('Validasi user gagal.', 422, $errors);
        }

        $payload = ['email' => $email, 'role' => $role];

        if ($password !== '') {
            $payload['password'] = $password;
        }

        if (!$this->userModel->skipValidation(true)->update($id, $payload)) {
            return $this->failMessage('User gagal diperbarui.', 500, $this->userModel->errors());
        }

        return $this->ok($this->safeUser($this->userModel->find($id)));
    }

    public function deleteUser($id)
    {
        $currentUser = ApiAuthContext::user();

        if ($currentUser && (int) $currentUser['id'] === (int) $id) {
            return $this->failMessage('Tidak dapat menghapus akun sendiri.', 422);
        }

        $user = $this->userModel->find($id);

        if (!$user) {
            return $this->failMessage('User tidak ditemukan.', 404);
        }

        if (!$this->userModel->delete($id)) {
            return $this->failMessage('User gagal dihapus.', 500);
        }

        return $this->ok(['message' => 'User berhasil dihapus.']);
    }

    private function movieInput(array $body): array
    {
        return [
            'title' => trim((string) ($body['title'] ?? '')),
            'description' => trim((string) ($body['description'] ?? '')),
            'genre' => trim((string) ($body['genre'] ?? '')),
            'year' => (int) ($body['year'] ?? 0),
            'video_path' => trim((string) ($body['video_path'] ?? $body['videoPath'] ?? '')),
            'poster_path' => trim((string) ($body['poster_path'] ?? $body['posterPath'] ?? 'placeholder.jpg')),
            'rating' => (float) ($body['rating'] ?? 0),
        ];
    }

    private function validateMoviePayload(array $payload): array
    {
        $errors = [];

        if ($payload['title'] === '') {
            $errors['title'] = 'Judul film wajib diisi.';
        }

        if ($payload['description'] === '') {
            $errors['description'] = 'Deskripsi film wajib diisi.';
        }

        if ($payload['genre'] === '') {
            $errors['genre'] = 'Genre wajib diisi.';
        }

        if ($payload['year'] < 1800 || $payload['year'] > 2200) {
            $errors['year'] = 'Tahun rilis tidak valid.';
        }

        if ($payload['video_path'] === '') {
            $errors['video_path'] = 'Sumber video wajib diisi.';
        }

        if ($payload['rating'] < 0 || $payload['rating'] > 10) {
            $errors['rating'] = 'Rating harus berada di antara 0 dan 10.';
        }

        return $errors;
    }

    private function validateUserPayload(string $email, string $role): array
    {
        $errors = [];

        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            $errors['email'] = 'Email tidak valid.';
        }

        if (!in_array($role, ['Admin', 'User'], true)) {
            $errors['role'] = 'Role harus Admin atau User.';
        }

        return $errors;
    }

    private function storePoster(string $fieldName): ?string
    {
        $this->posterUploadError = null;
        $file = $this->request->getFile($fieldName);

        if (!$file || $file->getError() === UPLOAD_ERR_NO_FILE) {
            return null;
        }

        if (!$file->isValid() || $file->hasMoved()) {
            $this->posterUploadError = $file->getErrorString() ?: 'File poster tidak valid.';
            return null;
        }

        $extension = strtolower($file->getExtension());
        if (!in_array($extension, ['jpg', 'jpeg', 'png', 'webp'], true)) {
            $this->posterUploadError = 'Format poster harus JPG, JPEG, PNG, atau WEBP.';
            return null;
        }

        $posterPath = ROOTPATH . 'public/uploads/posters';
        if (!is_dir($posterPath)) {
            mkdir($posterPath, 0777, true);
        }

        $name = $file->getRandomName();
        try {
            $file->move($posterPath, $name);
        } catch (\Throwable $exception) {
            $this->posterUploadError = 'Poster tidak dapat disimpan: ' . $exception->getMessage();
            return null;
        }

        return $name;
    }

    private function deletePosterFile(string $posterPath): void
    {
        $posterPath = $this->normalizePosterPath($posterPath);

        if ($posterPath === '' || $posterPath === 'placeholder.jpg' || str_starts_with($posterPath, 'http')) {
            return;
        }

        $file = ROOTPATH . 'public/uploads/posters/' . $posterPath;
        if (is_file($file)) {
            unlink($file);
        }
    }

    private function normalizePosterPath(string $posterPath): string
    {
        $posterPath = trim(str_replace('\\', '/', $posterPath));

        if ($posterPath === '' || str_starts_with($posterPath, 'http')) {
            return $posterPath;
        }

        $posterPath = ltrim($posterPath, '/');
        $prefix = 'uploads/posters/';
        $position = strrpos($posterPath, $prefix);

        if ($position !== false) {
            $posterPath = substr($posterPath, $position + strlen($prefix));
        }

        return basename($posterPath);
    }

    private function validatePosterPath(string $posterPath): ?string
    {
        $posterPath = trim($posterPath);

        if ($posterPath === '' || $posterPath === 'placeholder.jpg') {
            return 'Poster wajib dipilih.';
        }

        if (str_contains(strtolower($posterPath), 'tmdb') || str_contains(strtolower($posterPath), 'themoviedb')) {
            return 'Poster dari TMDB tidak digunakan. Pilih poster lokal dari perangkat.';
        }

        if (str_starts_with($posterPath, 'http')) {
            return null;
        }

        $file = ROOTPATH . 'public/uploads/posters/' . $this->normalizePosterPath($posterPath);

        if (!is_file($file)) {
            return 'File poster tidak ditemukan di folder uploads/posters.';
        }

        return null;
    }

    private function moviePayload(array $movie): array
    {
        $videoPath = (string) ($movie['video_path'] ?? '');
        $embedUrl = $videoPath;

        if ($videoPath !== '' && !str_starts_with($videoPath, 'http')) {
            $embedUrl = 'https://archive.org/embed/' . $videoPath;
        }

        return [
            'id' => (string) ($movie['id'] ?? ''),
            'title' => (string) ($movie['title'] ?? ''),
            'genre' => (string) ($movie['genre'] ?? ''),
            'year' => (int) ($movie['year'] ?? 0),
            'video_path' => $videoPath,
            'archive_embed_url' => $embedUrl,
            'poster_path' => (string) ($movie['poster_path'] ?? ''),
            'rating' => (float) ($movie['rating'] ?? 0),
            'description' => (string) ($movie['description'] ?? ''),
            'created_at' => $movie['created_at'] ?? null,
        ];
    }

    private function safeUser(array $user): array
    {
        unset($user['password']);
        return $user;
    }
}
