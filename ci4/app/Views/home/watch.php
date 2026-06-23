<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <title><?= $title ?></title>

    <link rel="stylesheet" href="<?= base_url('assets/css/watch.css') ?>">
</head>

<body>

<nav class="navbar">
    <div class="navbar-left">
        <a href="<?= base_url('/dashboard') ?>" class="logo">MOVIX</a>
        <ul class="nav-links">
            <li><a href="<?= base_url('/dashboard') ?>">Film</a></li>
            <li><a href="<?= base_url('genre') ?>">Genre</a></li>
            <li><a href="<?= base_url('favorite') ?>">Favorit</a></li>
        </ul>
    </div>
    <div class="navbar-right">
        <div class="user-profile" onclick="toggleUserMenu()">
            <div class="user-avatar">
                <?= strtoupper(substr(session('email'), 0, 1)) ?>
            </div>
            <div class="notification-badge"></div>
        </div>
        <div id="userMenu" class="user-menu">
            <a href="<?= base_url('/') ?>">Ke Landing Page</a>
            <a href="<?= base_url('auth/logout') ?>" class="logout">Logout</a>
        </div>
    </div>
</nav>  

<div class="watch-container">

    <div class="video-box">
        <iframe src="<?= $embed ?>" allowfullscreen></iframe>
    </div>

    <div class="film-infoo">
        <h1><?= esc($film['title']) ?></h1>
        <div class="meta">
            <?= esc($film['year'] ?? '') ?> • 
            <?= esc($film['genre'] ?? '') ?> • 
            ⭐ <?= number_format($film['rating'] ?? 0, 1) ?>
        </div>
        <p><?= esc($film['description'] ?? 'Tidak ada deskripsi tersedia.') ?></p>
    </div>

    <?php if(!empty($other_films)): ?>
    <div class="other-films-section">
        <h2 class="other-films-title">Film Lainnya</h2>
        <p class="other-films-subtitle">Jelajahi koleksi film lainnya</p>
        <div class="other-films-list">
            <?php foreach($other_films as $other): ?>
                <?php 
                    $other_poster = base_url('uploads/posters/' . ($other['poster_path'] ?? 'no-poster.jpg'));
                    $watchUrl = base_url('detail/' . $other['id']);
                ?>
                <div class="other-film-card" onclick="window.location.href='<?= $watchUrl ?>'">
                    <img src="<?= esc($other_poster) ?>" alt="<?= esc($other['title']) ?>" onerror="this.src='<?= base_url('assets/images/placeholder.jpg') ?>'">
                    <div class="other-film-title"><?= esc($other['title']) ?></div>
                    <div class="other-film-meta">
                        <?= esc($other['genre'] ?? '') ?> • <?= esc($other['year'] ?? '') ?>
                        <?php if(isset($other['rating']) && $other['rating'] > 0): ?>
                            • ⭐ <?= number_format($other['rating'], 1) ?>
                        <?php endif; ?>
                    </div>
                </div>
            <?php endforeach; ?>
        </div>
    </div>
    <?php endif; ?>

</div>

<script>
function toggleUserMenu() {
    document.getElementById("userMenu").classList.toggle("show");
}
document.addEventListener("click", function(e) {
    const menu = document.getElementById("userMenu");
    const profile = document.querySelector(".user-profile");

    if (!profile.contains(e.target)) {
        menu.classList.remove("show");
    }
});
</script>

</body>
</html>