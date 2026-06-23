<?php

namespace App\Libraries;

class ApiAuthContext
{
    private static ?array $user = null;
    private static ?string $token = null;

    public static function set(array $user, string $token): void
    {
        self::$user = $user;
        self::$token = $token;
    }

    public static function user(): ?array
    {
        return self::$user;
    }

    public static function token(): ?string
    {
        return self::$token;
    }
}
