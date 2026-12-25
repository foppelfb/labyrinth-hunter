<?php

declare(strict_types=1);

// GET: the top 10. POST {run, name, score, level}: submit a finished run.

require __DIR__ . '/../src/Board.php';

// Public data and no cookies, so any origin may read it: itch.io's is not fixed.
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');

function answer(int $status, array $body): never
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($body, JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

$method = $_SERVER['REQUEST_METHOD'];
if ($method === 'OPTIONS') {
    http_response_code(204);
    exit;
}

try {
    if ($method === 'GET') {
        answer(200, ['entries' => (new Board())->top()]);
    }
    if ($method !== 'POST') {
        answer(405, ['error' => 'method not allowed']);
    }
    $raw = file_get_contents('php://input', false, null, 0, 1025);
    $data = strlen($raw) <= 1024 ? json_decode($raw, true) : null;
    $problem = Board::problem($data);
    if ($problem !== null) {
        answer(422, ['error' => $problem]);
    }
    $board = new Board();
    [$outcome, $id] = $board->add($data, $_SERVER['REMOTE_ADDR'] ?? '');
    if ($outcome === 'limited') {
        answer(429, ['error' => 'too many submissions']);
    }
    answer($outcome === 'added' ? 201 : 200, ['rank' => $board->rank($id), 'entries' => $board->top()]);
} catch (Throwable $e) {
    error_log('scoreboard: ' . $e->getMessage());
    answer(503, ['error' => 'unavailable']);
}
