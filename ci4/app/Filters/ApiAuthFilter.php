<?php

namespace App\Filters;

use App\Models\ApiTokenModel;
use App\Models\UserModel;
use App\Libraries\ApiAuthContext;
use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;

class ApiAuthFilter implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        $authHeader = $request->getHeaderLine('Authorization');

        if (!preg_match('/Bearer\s+(.+)/i', $authHeader, $matches)) {
            return service('response')
                ->setStatusCode(401)
                ->setJSON(['message' => 'Token tidak tersedia.']);
        }

        $tokenModel = new ApiTokenModel();
        $tokenRow = $tokenModel->findValidToken(trim($matches[1]));

        if (!$tokenRow) {
            return service('response')
                ->setStatusCode(401)
                ->setJSON(['message' => 'Token tidak valid atau sudah kedaluwarsa.']);
        }

        $userModel = new UserModel();
        $user = $userModel->find($tokenRow['user_id']);

        if (!$user) {
            return service('response')
                ->setStatusCode(401)
                ->setJSON(['message' => 'User tidak ditemukan.']);
        }

        if (in_array('admin', $arguments ?? [], true) && $user['role'] !== 'Admin') {
            return service('response')
                ->setStatusCode(403)
                ->setJSON(['message' => 'Akses admin dibutuhkan.']);
        }

        unset($user['password']);
        ApiAuthContext::set($user, trim($matches[1]));

        return null;
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
        return null;
    }
}
