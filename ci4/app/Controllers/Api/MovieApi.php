<?php

namespace App\Controllers\Api;

use App\Models\FilmModel;

class MovieApi extends BaseApiController
{
    private FilmModel $filmModel;

    public function __construct()
    {
        $this->filmModel = new FilmModel();
    }

    public function index()
    {
        $page = max(1, (int) ($this->request->getGet('page') ?? 1));
        $limit = min(100, max(1, (int) ($this->request->getGet('limit') ?? 20)));
        $query = trim((string) ($this->request->getGet('q') ?? ''));
        $genre = trim((string) ($this->request->getGet('genre') ?? ''));

        $builder = $this->filmModel->orderBy('created_at', 'DESC');

        if ($query !== '') {
            $builder = $builder
                ->groupStart()
                ->like('title', $query)
                ->orLike('genre', $query)
                ->groupEnd();
        }

        if ($genre !== '') {
            $builder = $builder->like('genre', str_replace('-', ' ', $genre));
        }

        $movies = $builder->paginate($limit, 'default', $page);

        return $this->ok($this->moviesPayload($movies));
    }

    public function show($id)
    {
        $movie = $this->filmModel->find($id);

        if (!$movie) {
            return $this->failMessage('Film tidak ditemukan.', 404);
        }

        return $this->ok($this->moviePayload($movie));
    }

    public function genres()
    {
        $movies = $this->filmModel->select('genre')->findAll();
        $counts = [];

        foreach ($movies as $movie) {
            foreach (explode(',', (string) ($movie['genre'] ?? '')) as $genre) {
                $name = trim($genre);
                if ($name === '') {
                    continue;
                }
                $slug = strtolower(str_replace(' ', '-', $name));
                $counts[$slug] ??= ['slug' => $slug, 'name' => $name, 'total' => 0];
                $counts[$slug]['total']++;
            }
        }

        return $this->ok(array_values($counts));
    }

    private function moviesPayload(array $movies): array
    {
        return array_map(fn ($movie) => $this->moviePayload($movie), $movies);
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
}
