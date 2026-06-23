<?php

namespace App\Database\Seeds;

use CodeIgniter\Database\Seeder;

class CreateDefaultUsers extends Seeder
{
    public function run()
    {
        $data = [
            [
                'email'    => 'admin@gmail.com',
                'password' => 'admin123',
                'role'     => 'Admin',
                'created_at' => date('Y-m-d H:i:s'),
            ],
            [
                'email'    => 'user@gmail.com',
                'password' => 'user123',
                'role'     => 'User',
                'created_at' => date('Y-m-d H:i:s'),
            ],
        ];

        $this->db->table('users')->insertBatch($data);
    }
}
