<?php

declare(strict_types=1);

require __DIR__ . '/../../src/Board.php';

header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');
header('Referrer-Policy: no-referrer');
header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'");

session_name('maze_admin');
session_set_cookie_params(['secure' => true, 'httponly' => true, 'samesite' => 'Strict']);
session_start(['use_strict_mode' => true]);

function e(string $text): string
{
    return htmlspecialchars($text, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

function back(): never
{
    header('Location: ./', true, 303);
    exit;
}

$board = new Board();
$address = $_SERVER['REMOTE_ADDR'] ?? '';
$signedIn = !empty($_SESSION['admin']);
$_SESSION['csrf'] ??= bin2hex(random_bytes(32));
$message = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $field = fn (string $name): string => is_string($_POST[$name] ?? null) ? $_POST[$name] : '';
    $action = $field('action');
    if (!hash_equals($_SESSION['csrf'], $field('csrf'))) {
        http_response_code(403);
        $message = 'That form has expired. Try again.';
    } elseif ($action === 'login') {
        if ($board->loginBlocked($address)) {
            http_response_code(429);
            $message = 'Too many attempts. Wait 15 minutes.';
        } elseif (password_verify($field('password'), $board->config['admin_password_hash'])) {
            session_regenerate_id(true);
            $_SESSION['admin'] = true;
            back();
        } else {
            $board->loginFailed($address);
            http_response_code(401);
            $message = 'Wrong password.';
        }
    } elseif (!$signedIn) {
        http_response_code(403);
        $message = 'Sign in first.';
    } elseif ($action === 'logout') {
        $_SESSION = [];
        session_destroy();
        back();
    } elseif ($action === 'delete') {
        $board->delete($field('id'));
        back();
    } elseif ($action === 'rename') {
        if ($board->rename($field('id'), $field('name'))) {
            back();
        }
        http_response_code(422);
        $message = 'A name has 1 to 10 printable characters.';
    }
}

$csrf = '<input type="hidden" name="csrf" value="' . e($_SESSION['csrf']) . '">';
?>
<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Labyrinth Hunter leaderboard</title>
<style>
body { font-family: system-ui, sans-serif; margin: 2rem; }
table { border-collapse: collapse; }
td, th { border-bottom: 1px solid #ccc; padding: .3rem .8rem; text-align: left; }
form { display: inline; }
</style>
<h1>Leaderboard admin</h1>
<?php if ($message !== '') : ?>
<p role="alert"><?= e($message) ?></p>
<?php endif ?>
<?php if (!$signedIn) : ?>
<form method="post">
    <?= $csrf ?>
    <input type="hidden" name="action" value="login">
    <label>Password <input type="password" name="password" required autofocus></label>
    <button>Sign in</button>
</form>
<?php else : ?>
<form method="post"><?= $csrf ?><input type="hidden" name="action" value="logout"><button>Sign out</button></form>
<table>
    <tr><th>Rank</th><th>Name</th><th>Score</th><th>Level</th><th>Date (UTC)</th><th>IP address (7 days)</th><th></th></tr>
    <?php foreach ($board->entries() as $i => $entry) : ?>
    <tr>
        <td><?= $i + 1 ?></td>
        <td>
            <form method="post">
                <?= $csrf ?>
                <input type="hidden" name="action" value="rename">
                <input type="hidden" name="id" value="<?= e($entry['id']) ?>">
                <input name="name" value="<?= e($entry['name']) ?>" maxlength="10" size="12">
                <button>Rename</button>
            </form>
        </td>
        <td><?= $entry['score'] ?></td>
        <td><?= $entry['level'] ?></td>
        <td><?= gmdate('Y-m-d H:i', $entry['time']) ?></td>
        <td><?= e((string) ($entry['address'] ?? '')) ?></td>
        <td>
            <form method="post">
                <?= $csrf ?>
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="id" value="<?= e($entry['id']) ?>">
                <button>Delete</button>
            </form>
        </td>
    </tr>
    <?php endforeach ?>
</table>
<?php endif ?>
