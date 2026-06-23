<?php

namespace App\Controllers\Api;

use App\Libraries\ApiAuthContext;
use App\Models\ApiTokenModel;
use App\Models\UserModel;

class AuthApi extends BaseApiController
{
    public function login()
    {
        $body = $this->jsonBody();
        $email = trim((string) ($body['email'] ?? ''));
        $password = (string) ($body['password'] ?? '');
        $loginType = strtolower((string) ($body['login_type'] ?? $body['loginType'] ?? 'user'));

        if ($email === '' || $password === '') {
            return $this->failMessage('Email dan password wajib diisi.', 422);
        }

        $userModel = new UserModel();
        $user = $userModel->verifyPassword($email, $password);

        if (!$user) {
            return $this->failMessage('Email atau password salah.', 401);
        }

        $expectedRole = $loginType === 'admin' ? 'Admin' : 'User';
        if ($user['role'] !== $expectedRole) {
            return $this->failMessage("Akun ini tidak memiliki akses {$expectedRole}.", 403);
        }

        $tokenModel = new ApiTokenModel();
        $token = $tokenModel->createToken((int) $user['id']);

        unset($user['password']);

        return $this->ok([
            'token' => $token,
            'user' => $user,
        ]);
    }

    public function register()
    {
        $body = $this->jsonBody();

        $validation = service('validation');
        $validation->setRules([
            'email' => 'required|valid_email|is_unique[users.email]',
            'password' => 'required|min_length[6]',
            'confirm_password' => 'required|matches[password]',
        ]);

        if (!$validation->run($body)) {
            return $this->failMessage('Validasi gagal.', 422, $validation->getErrors());
        }

        $userModel = new UserModel();
        $userId = $userModel->insert([
            'email' => $body['email'],
            'password' => $body['password'],
            'role' => 'User',
            'created_at' => date('Y-m-d H:i:s'),
        ], true);

        if (!$userId) {
            return $this->failMessage('Pendaftaran gagal.', 500, $userModel->errors());
        }

        $user = $userModel->find($userId);
        unset($user['password']);

        return $this->ok(['user' => $user], 201);
    }

    public function me()
    {
        return $this->ok(['user' => ApiAuthContext::user()]);
    }

    public function logout()
    {
        $token = ApiAuthContext::token();

        if ($token) {
            (new ApiTokenModel())->revokeToken($token);
        }

        return $this->ok(['message' => 'Logout berhasil.']);
    }
}
