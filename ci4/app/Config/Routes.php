<?php

use CodeIgniter\Router\RouteCollection;

/**
 * @var RouteCollection $routes
 */

// Landing Page Movix
$routes->get('/', 'Landing::index');

// Akses LandingPages
$routes->get('landingpages', 'LandingPages::index');
$routes->get('landingpages/index', 'LandingPages::index');

// Auth
$routes->group('auth', function($routes) {
    $routes->get('register', 'Auth::register');
    $routes->post('register', 'Auth::processRegister');
    $routes->get('login', 'Auth::login');
    $routes->post('login', 'Auth::processLogin');
    $routes->get('logout', 'Auth::logout');
});

// Admin Panel
$routes->group('admin', ['filter' => 'auth'], function($routes) {
    $routes->get('dashboard', 'Admin::dashboard');
    $routes->get('kelolafilm', 'Admin::kelolafilm');
    $routes->get('kelolauser', 'Admin::kelolauser');
    $routes->post('tambah-film', 'Admin::tambahFilm');
    $routes->get('delete-film/(:num)', 'Admin::deleteFilm/$1');
    $routes->get('delete-user/(:num)', 'Admin::deleteUser/$1');
});

// User / Home
$routes->group('', ['filter' => 'auth'], function($routes) {
    $routes->get('dashboard', 'Home::dashboard');
    $routes->get('watch/(:num)', 'Home::watch/$1');
    $routes->get('detail/(:num)', 'Home::detail/$1');
    $routes->get('genre', 'Genre::index');
    $routes->get('genre/(:any)', 'Genre::show/$1');
});

// Favorite
$routes->get('favorite', 'Favorite::index', ['filter' => 'auth']);
$routes->post('favorite/toggle', 'Favorite::toggle');

// JSON API for Flutter mobile app
$routes->group('api', function($routes) {
    $routes->options('(:any)', 'Api\PreflightApi::index');
    $routes->post('auth/login', 'Api\AuthApi::login');
    $routes->post('auth/register', 'Api\AuthApi::register');
    $routes->get('auth/me', 'Api\AuthApi::me', ['filter' => 'apiAuth']);
    $routes->post('auth/logout', 'Api\AuthApi::logout', ['filter' => 'apiAuth']);

    $routes->get('movies', 'Api\MovieApi::index');
    $routes->get('movies/genres', 'Api\MovieApi::genres');
    $routes->get('movies/(:num)', 'Api\MovieApi::show/$1');

    $routes->group('admin', ['filter' => 'apiAuth:admin'], function($routes) {
        $routes->get('stats', 'Api\AdminApi::stats');
        $routes->get('movies', 'Api\AdminApi::movies');
        $routes->post('movies', 'Api\AdminApi::createMovie');
        $routes->post('movies/(:num)', 'Api\AdminApi::updateMovie/$1');
        $routes->put('movies/(:num)', 'Api\AdminApi::updateMovie/$1');
        $routes->patch('movies/(:num)', 'Api\AdminApi::updateMovie/$1');
        $routes->delete('movies/(:num)', 'Api\AdminApi::deleteMovie/$1');

        $routes->get('users', 'Api\AdminApi::users');
        $routes->post('users', 'Api\AdminApi::createUser');
        $routes->put('users/(:num)', 'Api\AdminApi::updateUser/$1');
        $routes->patch('users/(:num)', 'Api\AdminApi::updateUser/$1');
        $routes->delete('users/(:num)', 'Api\AdminApi::deleteUser/$1');
    });
});
