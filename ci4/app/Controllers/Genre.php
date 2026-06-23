<?php

namespace App\Controllers;

use App\Models\FilmModel;

class Genre extends BaseController
{
    public function index()
    {
        $filmModel = new FilmModel();

        $genreList = [
            'Action', 'Drama', 'Comedy', 'Horror', 
            'Romance', 'Animation', 'Thriller', 'Sci-Fi'
        ];

        $genres = [];

        foreach ($genreList as $genreName) {
            $total = $filmModel
                ->like('genre', $genreName, 'both')
                ->countAllResults();

            $genres[strtolower($genreName)] = [
                'name'  => $genreName,
                'total' => $total
            ];
        }

        return view('genre/index', [
            'genres' => $genres
        ]);
    }

    public function show($genreName)
    {
        $filmModel = new FilmModel();

        $films = $filmModel
            ->like('genre', $genreName, 'both')
            ->findAll();

        return view('genre/genre_movies', [
            'films'     => $films,
            'genreName' => ucfirst($genreName)
        ]);
    }
}