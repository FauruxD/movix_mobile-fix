<?php
$userFavorites = $userFavorites ?? [];
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= esc($title) ?></title>

    <meta name="csrf-name" content="<?= csrf_token() ?>">
    <meta name="csrf-hash" content="<?= csrf_hash() ?>">

    <link rel="stylesheet" href="<?= base_url('assets/css/main.css') ?>">
    <style>
        .film-favorite { background: transparent; border: 0; font-size:18px; cursor:pointer; }
        .film-favorite.favorited { transform: scale(1.05); transition: .12s ease; }
    </style>
</head>
<body>

<nav class="navbar">
    <div class="navbar-left">
        <a href="<?= base_url('/dashboard') ?>" class="logo">MOVIX</a>
        <ul class="nav-links">
            <li><a href="<?= base_url('/dashboard') ?>" class="active">Film</a></li>
            <li><a href="<?= base_url('genre') ?>">Genre</a></li>
            <li><a href="<?= base_url('favorite') ?>">Favorit</a></li>
        </ul>
    </div>

    <div class="navbar-right">
        <div class="search-box">
            <span class="search-icon"></span>
            <input type="text" placeholder="Cari film..." id="searchInput">
        </div>

        <div class="user-profile" onclick="toggleUserMenu()">
            <div class="user-avatar">
                <?= isset($user['email']) ? strtoupper(substr($user['email'], 0, 1)) : 'U' ?>
            </div>
            <div class="notification-badge"></div>
        </div>

        <div id="userMenu" class="user-menu">
            <a href="<?= base_url('/') ?>">Ke Landing Page</a>
            <a href="<?= base_url('auth/logout') ?>" class="logout">Logout</a>
        </div>
    </div>
</nav>

<div class="main-content">

    <div class="hero-section">
        <h1>Koleksi Film</h1>
        <p>Temukan film terbaik untuk Anda</p>
    </div>

    <div class="filter-container">
        <div class="filter-box">
            <div class="filter-item">
                <label>Genre</label>
                <select id="genreFilter">
                    <option value="">Semua Genre</option>
                    <option value="Action">Action</option>
                    <option value="Drama">Drama</option>
                    <option value="Comedy">Comedy</option>
                    <option value="Horror">Horror</option>
                    <option value="Romance">Romance</option>
                    <option value="Sci-Fi">Sci-Fi</option>
                    <option value="Thriller">Thriller</option>
                </select>
            </div>

            <div class="filter-item">
                <label>Tahun</label>
                <select id="yearFilter">
                    <option value="">Semua Tahun</option>
                    <?php for ($y = (int)date('Y'); $y >= 1990; $y--): ?>
                        <option value="<?= $y ?>"><?= $y ?></option>
                    <?php endfor; ?>
                </select>
            </div>

            <div class="filter-item">
                <label>Rating</label>
                <select id="ratingFilter">
                    <option value="">Semua Rating</option>
                    <option value="9">9+ ⭐</option>
                    <option value="8">8+ ⭐</option>
                    <option value="7">7+ ⭐</option>
                    <option value="6">6+ ⭐</option>
                </select>
            </div>

            <div class="filter-item">
                <label>Urutkan</label>
                <select id="sortFilter">
                    <option value="popularitas">Popularitas</option>
                    <option value="newest">Terbaru</option>
                    <option value="oldest">Terlama</option>
                    <option value="rating">Rating Tertinggi</option>
                </select>
            </div>
        </div>
    </div>

    <?php if (!empty($trending_films)): ?>
    <div class="section-header"><h2>Film Trending</h2></div>

    <div class="trending-container">
        <?php
            $t = $trending_films[0];
            $t_poster = base_url('uploads/posters/' . ($t['poster_path'] ?? 'placeholder.jpg'));
        ?>
        <div class="trending-main" onclick="window.location.href='<?= base_url('detail/' . $t['id']) ?>';" style="cursor: pointer;">
            <img src="<?= esc($t_poster) ?>"
                alt="<?= esc($t['title']) ?>"
                onerror="this.src='<?= base_url('assets/images/placeholder.jpg') ?>';">

            <div class="trending-overlay">
                <span class="trending-badge"><?= number_format($t['rating'] ?? 0, 1) ?></span>
                <span class="trending-badge">Trending</span>

                <h3><?= esc($t['title']) ?></h3>
                <p><?= esc($t['year'] ?? '') ?></p>

                <a href="<?= base_url('detail/' . $t['id']) ?>" 
                    class="watch-btn" 
                    onclick="event.stopPropagation();">▶ Watch Now</a>
            </div>
        </div>

        <div class="trending-list">
            <?php for ($i = 1; $i < 4 && $i < count($trending_films); $i++): 
                $tr = $trending_films[$i];
                $tr_poster = base_url('uploads/posters/' . ($tr['poster_path'] ?? 'placeholder.jpg'));
            ?>
                <div class="trending-item" onclick="window.location.href='<?= base_url('detail/' . $tr['id']) ?>';" style="cursor: pointer;">
                    <img src="<?= esc($tr_poster) ?>"
                        alt="<?= esc($tr['title']) ?>"
                        onerror="this.src='<?= base_url('assets/images/placeholder.jpg') ?>';">

                    <span class="trending-item-badge"><?= number_format($tr['rating'] ?? 0, 1) ?></span>

                    <div class="trending-item-overlay">
                        <h4><?= esc($tr['title']) ?></h4>
                        <p><?= esc($tr['year'] ?? '') ?></p>
                    </div>
                </div>
            <?php endfor; ?>
        </div>
    </div>
    <?php endif; ?>

    <div class="section-header"><h2>Semua Film</h2></div>

    <div class="film-grid" id="filmGrid">
        <?php foreach ($films as $film): ?>
            <?php
                $poster = base_url('uploads/posters/' . ($film['poster_path'] ?? 'no-poster.jpg'));
                $isFav = in_array($film['id'], $userFavorites) ? true : false;
                $jsTitle = addslashes($film['title'] ?? '');
                $jsPoster = addslashes($poster);
            ?>
            <div class="film-card"
                onclick="window.location.href='<?= base_url('detail/' . $film['id']) ?>';"
                data-id="<?= esc($film['id']) ?>"
                data-url="<?= base_url('detail/' . $film['id']) ?>"
                data-genre="<?= esc($film['genre'] ?? '') ?>"
                data-year="<?= esc($film['year'] ?? '') ?>"
                data-rating="<?= esc($film['rating'] ?? 0) ?>">

                <img src="<?= esc($poster) ?>"
                    alt="<?= esc($film['title']) ?>"
                    class="film-poster"
                    onerror="this.src='<?= base_url('assets/images/placeholder.jpg') ?>'">

                <span class="film-rating"><?= number_format($film['rating'] ?? 0, 1) ?></span>

                <button class="film-favorite <?= $isFav ? 'favorited' : '' ?>"
                        onclick="event.stopPropagation(); toggleFavorite(<?= (int)$film['id'] ?>, '<?= $jsTitle ?>', '<?= $jsPoster ?>', this)">
                    <?= $isFav ? '❤️' : '♡' ?>
                </button>

                <div class="film-info">
                    <h3 class="film-title"><?= esc($film['title']) ?></h3>
                    <div class="film-meta">
                        <span><?= esc($film['genre'] ?? '-') ?></span>
                        <span><?= esc($film['year'] ?? '-') ?></span>
                    </div>
                </div>
            </div>
        <?php endforeach; ?>
    </div>

    <div class="category-section">
        <div class="section-header"><h2>Jelajahi Kategori</h2></div>

        <div class="category-grid category-box-style">
            <div class="category-card" onclick="filterByGenre('Action')">💥 Action</div>
            <div class="category-card" onclick="filterByGenre('Romance')">💕 Romance</div>
            <div class="category-card" onclick="filterByGenre('Comedy')">😄 Comedy</div>
            <div class="category-card" onclick="filterByGenre('Horror')">👻 Horror</div>
            <div class="category-card" onclick="filterByGenre('Sci-Fi')">🚀 Sci-Fi</div>
            <div class="category-card" onclick="filterByGenre('Thriller')">👁️ Thriller</div>
        </div>
    </div>

</div>

<footer class="footer">
    <div class="footer-content">
        <div class="footer-section">
            <h3>Movix</h3>
            <p>Platform streaming film terbaik dengan koleksi lengkap dari berbagai genre.</p>
        </div>

        <div class="footer-section">
            <h3>Genre</h3>
            <ul class="footer-links">
                <li><a href="#">Action</a></li>
                <li><a href="#">Drama</a></li>
                <li><a href="#">Comedy</a></li>
                <li><a href="#">Romance</a></li>
                <li><a href="#">Horror</a></li>
            </ul>
        </div>

        <div class="footer-section">
            <h3>Bantuan</h3>
            <ul class="footer-links">
                <li><a href="#">FAQ</a></li>
                <li><a href="#">Kontak</a></li>
                <li><a href="#">Kebijakan</a></li>
                <li><a href="#">Syarat & Ketentuan</a></li>
            </ul>
        </div>

        <div class="footer-section">
            <h3>Newsletter</h3>
            <p>Dapatkan update film terbaru!</p>
            <form class="newsletter-form" onsubmit="return false;">
                <input type="email" placeholder="Email Anda">
                <button type="submit">→</button>
            </form>
        </div>
    </div>

    <div class="footer-bottom">
        © <?= date('Y') ?> Movix. All rights reserved.
    </div>
</footer>

<script>
const csrfName = document.querySelector('meta[name="csrf-name"]').content;
let csrfHash = document.querySelector('meta[name="csrf-hash"]').content;

function toggleUserMenu() {
    document.getElementById("userMenu").classList.toggle("show");
}

window.addEventListener('click', function(e) {
    if (!e.target.closest('.user-profile')) {
        document.getElementById("userMenu").classList.remove("show");
    }
});

const filmGrid = document.getElementById("filmGrid");
const searchInput = document.getElementById("searchInput");
const genreFilter = document.getElementById("genreFilter");
const yearFilter = document.getElementById("yearFilter");
const ratingFilter = document.getElementById("ratingFilter");
const sortFilter = document.getElementById("sortFilter");

let notFoundMsg = document.createElement("div");
notFoundMsg.innerHTML = "Tidak ada film ditemukan...";
notFoundMsg.style.textAlign = "center";
notFoundMsg.style.padding = "40px";
notFoundMsg.style.color = "#8899aa";
notFoundMsg.style.fontSize = "18px";
notFoundMsg.style.display = "none";
filmGrid.parentNode.insertBefore(notFoundMsg, filmGrid.nextSibling);

function applyAll() {
    const keyword = searchInput.value.toLowerCase();
    const genre = genreFilter.value.toLowerCase();
    const year = yearFilter.value;
    const rating = ratingFilter.value;
    const sort = sortFilter.value;

    const cards = Array.from(document.querySelectorAll(".film-card"));
    let visibleCards = [];

    cards.forEach(card => {
        const title = (card.querySelector(".film-title")?.innerText || '').toLowerCase();
        const filmGenre = (card.dataset.genre || '').toLowerCase();
        const filmGenres = filmGenre.split(',').map(g => g.trim());
        const filmYear = card.dataset.year || '';
        const filmRating = parseFloat(card.dataset.rating || 0);

        let visible = true;

        if (keyword && !title.includes(keyword) && !filmGenre.includes(keyword))
            visible = false;
        if (genre && !filmGenres.includes(genre))
            visible = false;
        if (year && filmYear !== year)
            visible = false;
        if (rating && filmRating < parseFloat(rating))
            visible = false;

        card.style.display = visible ? "block" : "none";
        if (visible) visibleCards.push(card);
    });

    visibleCards.sort((a, b) => {
        let rA = parseFloat(a.dataset.rating || 0);
        let rB = parseFloat(b.dataset.rating || 0);
        let yA = parseInt(a.dataset.year || 0);
        let yB = parseInt(b.dataset.year || 0);

        switch (sort) {
            case "rating":
                return rB - rA;
            case "newest":
                return yB - yA;
            case "oldest":
                return yA - yB;
            default:
                return 0;
        }
    });

    visibleCards.forEach(card => filmGrid.appendChild(card));
    notFoundMsg.style.display = visibleCards.length === 0 ? "block" : "none";
}

let debounceTimer;
searchInput.addEventListener("keyup", (e) => {
    clearTimeout(debounceTimer);
    debounceTimer = setTimeout(applyAll, 250);
});

genreFilter.addEventListener("change", applyAll);
yearFilter.addEventListener("change", applyAll);
ratingFilter.addEventListener("change", applyAll);
sortFilter.addEventListener("change", applyAll);

searchInput.addEventListener("keydown", e => {
    if (e.key === "Enter") {
        e.preventDefault();
        applyAll();
    }
});

function filterByGenre(genre) {
    genreFilter.value = genre;
    applyAll();
    window.scrollTo({ top: 0, behavior: 'smooth' });
}

function toggleFavorite(movieId, title, poster_path, btn) {
    const payload = {
        movie_id: movieId,
        title: title,
        poster_path: poster_path
    };
    payload[csrfName] = csrfHash;

    fetch("<?= base_url('/favorite/toggle') ?>", {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
            "X-Requested-With": "XMLHttpRequest"
        },
        body: JSON.stringify(payload)
    })
    .then(res => {
        const newCsrf = res.headers.get('X-CSRF-Hash');
        if (newCsrf) {
            csrfHash = newCsrf;
            document.querySelector('meta[name="csrf-hash"]').content = newCsrf;
        }
        return res.json();
    })
    .then(res => {
        if (res.status === "added") {
            btn.innerHTML = "❤️";
            btn.classList.add("favorited");
        } else if (res.status === "removed") {
            btn.innerHTML = "♡";
            btn.classList.remove("favorited");
        } else {
            console.warn('Unknown response', res);
        }
    })
    .catch(err => {
        console.error(err);
        alert('Gagal menyimpan favorit. Coba lagi.');
    });
}
</script>
</body>
</html>