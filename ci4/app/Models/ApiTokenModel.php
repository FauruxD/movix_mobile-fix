<?php

namespace App\Models;

use CodeIgniter\Model;

class ApiTokenModel extends Model
{
    protected $table            = 'api_tokens';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $protectFields    = true;
    protected $allowedFields    = ['user_id', 'token', 'created_at', 'expires_at', 'revoked_at'];

    protected $useTimestamps = false;

    public function createToken(int $userId): string
    {
        $token = bin2hex(random_bytes(32));

        $this->insert([
            'user_id' => $userId,
            'token' => $token,
            'created_at' => date('Y-m-d H:i:s'),
            'expires_at' => date('Y-m-d H:i:s', strtotime('+30 days')),
            'revoked_at' => null,
        ]);

        return $token;
    }

    public function findValidToken(string $token): ?array
    {
        $row = $this
            ->where('token', $token)
            ->where('revoked_at', null)
            ->first();

        if (!$row) {
            return null;
        }

        if (!empty($row['expires_at']) && strtotime($row['expires_at']) < time()) {
            return null;
        }

        return $row;
    }

    public function revokeToken(string $token): bool
    {
        return (bool) $this
            ->where('token', $token)
            ->set(['revoked_at' => date('Y-m-d H:i:s')])
            ->update();
    }
}
