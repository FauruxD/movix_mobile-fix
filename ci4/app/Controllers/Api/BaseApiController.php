<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use CodeIgniter\HTTP\ResponseInterface;

abstract class BaseApiController extends BaseController
{
    protected function ok(array $data = [], int $status = 200): ResponseInterface
    {
        return $this->response
            ->setStatusCode($status)
            ->setJSON($data);
    }

    protected function failMessage(string $message, int $status = 400, array $errors = []): ResponseInterface
    {
        $payload = ['message' => $message];

        if (!empty($errors)) {
            $payload['errors'] = $errors;
        }

        return $this->response
            ->setStatusCode($status)
            ->setJSON($payload);
    }

    protected function jsonBody(): array
    {
        $contentType = strtolower($this->request->getHeaderLine('Content-Type'));

        if (str_contains($contentType, 'json')) {
            $body = trim((string) $this->request->getBody());

            if ($body !== '') {
                $json = json_decode($body, true);

                if (json_last_error() === JSON_ERROR_NONE && is_array($json)) {
                    return $json;
                }

                return [];
            }
        }

        $post = $this->request->getPost();

        if (is_array($post) && !empty($post)) {
            return $post;
        }

        $raw = $this->request->getRawInput();

        return is_array($raw) ? $raw : [];
    }
}
