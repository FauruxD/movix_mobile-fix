<?php

namespace App\Controllers\Api;

class PreflightApi extends BaseApiController
{
    public function index()
    {
        return $this->response->setStatusCode(204);
    }
}
