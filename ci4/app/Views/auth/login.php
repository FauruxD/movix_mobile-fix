<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Movix</title>
    <link rel="stylesheet" href="<?= base_url('assets/css/auth.css') ?>">
</head>
<body>
    <div class="container">
        <div class="logo-section">
            <h1>Movix</h1>
            <p>Masuk ke akun Anda</p>
        </div>

        <div class="tab-buttons">
            <button type="button" class="tab-btn active" id="userTab">User</button>
            <button type="button" class="tab-btn" id="adminTab">Admin</button>
        </div>

        <?php if (session()->getFlashdata('error')): ?>
            <div class="alert alert-error">
                <?= session()->getFlashdata('error') ?>
            </div>
        <?php endif; ?>

        <?php if (session()->getFlashdata('success')): ?>
            <div class="alert alert-success">
                <?= session()->getFlashdata('success') ?>
            </div>
        <?php endif; ?>

        <form action="<?= base_url('auth/login') ?>" method="POST" id="loginForm">
            <input type="hidden" name="login_type" id="loginType" value="user">
            
            <div class="form-group">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" placeholder="Masukkan email Anda" required>
            </div>

            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" placeholder="Masukkan password" required>
            </div>

            <div class="remember-forgot">
                <label class="remember">
                    <input type="checkbox" name="remember" value="1">
                    <span>Ingat saya</span>
                </label>
                <a href="#" class="forgot-link">Lupa password?</a>
            </div>

            <button type="submit" class="submit-btn">Masuk</button>
        </form>

        <div class="register-link">
            Belum Punya Akun? <a href="<?= base_url('auth/register') ?>">Daftar sekarang</a>
        </div>
    </div>

    <script>
        const userTab = document.getElementById('userTab');
        const adminTab = document.getElementById('adminTab');
        const loginTypeInput = document.getElementById('loginType');

        userTab.addEventListener('click', function() {
            userTab.classList.add('active');
            adminTab.classList.remove('active');
            loginTypeInput.value = 'user';
        });

        adminTab.addEventListener('click', function() {
            adminTab.classList.add('active');
            userTab.classList.remove('active');
            loginTypeInput.value = 'admin'; 
        });
    </script>
</body>
</html>