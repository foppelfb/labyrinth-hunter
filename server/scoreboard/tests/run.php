<?php

declare(strict_types=1);

// php tests/run.php  — starts a throwaway redis-server and php -S. Needs both on the PATH and curl.

$root = dirname(__DIR__);
require $root . '/src/Board.php';

$dir = sys_get_temp_dir() . '/scoreboard-test-' . bin2hex(random_bytes(4));
mkdir($dir);

function freePort(): int
{
    $socket = stream_socket_server('tcp://127.0.0.1:0');
    $port = (int) substr(strrchr(stream_socket_get_name($socket, false), ':'), 1);
    fclose($socket);
    return $port;
}

function waitFor(int $port): void
{
    for ($i = 0; $i < 100; $i++) {
        if ($socket = @fsockopen('127.0.0.1', $port)) {
            fclose($socket);
            return;
        }
        usleep(50000);
    }
    exit("nothing listens on port $port\n");
}

$redisPort = freePort();
$webPort = freePort();
$config = [
    'redis' => ['host' => '127.0.0.1', 'port' => $redisPort],
    'prefix' => 'test:',
    'admin_password_hash' => password_hash('secret', PASSWORD_DEFAULT),
    'salt' => 'test-salt',
];
file_put_contents("$dir/config.php", '<?php return ' . var_export($config, true) . ';');

$quiet = [1 => ['file', "$dir/log", 'a'], 2 => ['file', "$dir/log", 'a']];
$processes = [
    proc_open(['redis-server', '--port', (string) $redisPort, '--save', '', '--appendonly', 'no', '--dir', $dir], $quiet, $pipes),
    proc_open([PHP_BINARY, '-d', "session.save_path=$dir", '-S', "127.0.0.1:$webPort", '-t', "$root/public"],
        $quiet, $pipes, null, getenv() + ['SCOREBOARD_CONFIG' => "$dir/config.php"]),
];
register_shutdown_function(function () use ($processes, $dir) {
    array_map('proc_terminate', $processes);
    array_map('unlink', glob("$dir/*"));
    rmdir($dir);
});
waitFor($redisPort);
waitFor($webPort);
$redis = new Predis\Client($config['redis']);

/** @return array{status: int, headers: string, body: string, json: mixed, cookie: ?string} */
function request(string $method, string $path = '/', ?string $body = null, ?string $cookie = null): array
{
    global $webPort;
    $curl = curl_init("http://127.0.0.1:$webPort$path");
    curl_setopt_array($curl, [CURLOPT_CUSTOMREQUEST => $method, CURLOPT_RETURNTRANSFER => true, CURLOPT_HEADER => true]);
    if ($body !== null) {
        curl_setopt($curl, CURLOPT_POSTFIELDS, $body);
    }
    if ($cookie !== null) {
        curl_setopt($curl, CURLOPT_COOKIE, $cookie);
    }
    $answer = curl_exec($curl);
    $size = curl_getinfo($curl, CURLINFO_HEADER_SIZE);
    $headers = substr($answer, 0, $size);
    preg_match_all('/^Set-Cookie: (maze_admin=[^;]+)/mi', $headers, $cookies);
    return [
        'status' => curl_getinfo($curl, CURLINFO_RESPONSE_CODE),
        'headers' => $headers,
        'body' => substr($answer, $size),
        'json' => json_decode(substr($answer, $size), true),
        'cookie' => $cookies[1] ? end($cookies[1]) : null,
    ];
}

function submit(string $name, int $score, int $level = 9, ?string $run = null): array
{
    $run ??= bin2hex(random_bytes(16));
    return request('POST', '/', json_encode(compact('run', 'name', 'score', 'level')));
}

$failed = 0;
$count = 0;
function check(bool $ok, string $what): void
{
    global $failed, $count;
    $count++;
    if (!$ok) {
        $failed++;
        echo "FAIL $what\n";
    }
}

// Reading
$r = request('GET');
check($r['status'] === 200 && $r['json'] === ['entries' => []], 'empty board');
check(str_contains($r['headers'], 'Access-Control-Allow-Origin: *'), 'CORS on GET');
$r = request('OPTIONS');
check($r['status'] === 204 && str_contains($r['headers'], 'Access-Control-Allow-Headers: Content-Type'), 'preflight');
check($redis->keys('*') === [], 'reading stored something');
check(request('PUT')['status'] === 405, 'PUT allowed');

// Refusals
$good = ['run' => str_repeat('a', 32), 'name' => 'Ann', 'score' => 500, 'level' => 3];
$bad = [
    'too high' => ['score' => 5000],
    'not a multiple' => ['score' => 510],
    'zero' => ['score' => 0],
    'level one' => ['level' => 1],
    'score as text' => ['score' => '500'],
    'level zero' => ['level' => 0],
    'empty name' => ['name' => '   '],
    'long name' => ['name' => 'abcdefghijk'],
    'control character' => ['name' => "a\nb"],
    'name as list' => ['name' => ['x']],
    'short run' => ['run' => 'abc'],
];
foreach ($bad as $what => $change) {
    check(request('POST', '/', json_encode($change + $good))['status'] === 422, "accepted: $what");
}
check(request('POST', '/', 'nonsense')['status'] === 422, 'accepted: not JSON');
check(request('POST', '/', str_repeat(' ', 2000) . json_encode($good))['status'] === 422, 'accepted: huge body');
check($redis->keys('*') === [], 'a refusal stored something');

// Order, repeats
$r = submit('first', 500, 3, $good['run']);
check($r['status'] === 201 && $r['json']['rank'] === 1, 'not added');
submit('second', 500);
$r = submit('Ümlaut-10!', 900);
check($r['json']['rank'] === 1, 'Unicode name of 10 characters');
check(array_column($r['json']['entries'], 'name') === ['Ümlaut-10!', 'first', 'second'], 'order of equal scores');
check(array_keys($r['json']['entries'][0]) === ['name', 'score', 'level'], 'public fields');
$r = submit('first', 500, 3, $good['run']);
check($r['status'] === 200 && count($r['json']['entries']) === 3, 'stored twice');

// Addresses and the limit
$ids = $redis->zrange('test:scores', 0, -1);
check($redis->get('test:ip:' . $ids[0]) === '127.0.0.1', 'address not recorded');
$ttl = $redis->ttl('test:ip:' . $ids[0]);
check($ttl > 7 * 86400 - 60 && $ttl <= 7 * 86400, "address kept for $ttl s");
check(count($redis->keys('test:ip:*')) === 3, 'a repeat recorded an address');
foreach ($redis->keys('test:rate:*') as $key) {
    check(!str_contains($key, '127.0.0.1') && $redis->ttl($key) <= 600, 'rate key');
}
for ($i = 3; $i < 10; $i++) {
    check(submit("p$i", 100)['status'] === 201, "submission " . ($i + 1) . " refused");
}
$before = count($redis->keys('*'));
check(submit('flood', 100)['status'] === 429, '11th accepted');
check(count($redis->keys('*')) === $before, 'the refused 11th stored something');
$r = request('GET');
check(count($r['json']['entries']) === 10, 'not 10 entries');

// Trimming
$redis->del($redis->keys('*'));
$board = (function () use ($dir) {
    putenv("SCOREBOARD_CONFIG=$dir/config.php");
    return new Board();
})();
for ($i = 1; $i <= Board::KEPT + 2; $i++) {
    $board->add(['run' => sprintf('%032d', $i), 'name' => 'n', 'score' => 25 * $i, 'level' => 999], "10.0.$i.1");
}
check($redis->zcard('test:scores') === Board::KEPT, 'not trimmed');
check(count($redis->keys('test:entry:*')) === Board::KEPT && count($redis->keys('test:ip:*')) === Board::KEPT, 'trimmed data left');
check($board->top()[0]['score'] === 25 * (Board::KEPT + 2), 'wrong ones trimmed');
$redis->del($redis->keys('*'));

// Admin
submit('<b>x</b>', 200);
submit('Rude', 900);
$r = request('GET', '/admin/');
check($r['status'] === 200 && !str_contains($r['body'], 'Rude'), 'entries without a session');
$flags = strtolower($r['headers']);
foreach (['secure', 'httponly', 'samesite=strict'] as $flag) {
    check(str_contains($flags, $flag), "cookie lacks $flag");
}
$cookie = $r['cookie'];
preg_match('/name="csrf" value="([0-9a-f]+)"/', $r['body'], $m);
$csrf = $m[1];
$rude = $redis->zrevrange('test:scores', 0, 0)[0];
$post = fn (array $fields, ?string $c) => request('POST', '/admin/', http_build_query($fields), $c);

$r = $post(['action' => 'delete', 'id' => $rude, 'csrf' => $csrf], $cookie);
check($r['status'] === 403 && $redis->zcard('test:scores') === 2, 'deleted without signing in');
$r = $post(['action' => 'login', 'password' => 'wrong', 'csrf' => $csrf], $cookie);
check($r['status'] === 401, 'wrong password');
$r = $post(['action' => 'login', 'password' => 'secret', 'csrf' => $csrf], $cookie);
check($r['status'] === 303 && $r['cookie'] !== null && $r['cookie'] !== $cookie, 'no new session on sign in');
$admin = $r['cookie'];
$r = request('GET', '/admin/', null, $admin);
check(str_contains($r['body'], 'Rude') && str_contains($r['body'], '127.0.0.1'), 'entries not listed');
check(str_contains($r['body'], '&lt;b&gt;x&lt;/b&gt;') && !str_contains($r['body'], '<b>x</b>'), 'markup not escaped');

$r = $post(['action' => 'delete', 'id' => $rude], $admin);
check($r['status'] === 403 && $redis->zcard('test:scores') === 2, 'deleted without a token');
$r = $post(['action' => 'rename', 'id' => $rude, 'name' => 'Kind', 'csrf' => $csrf], $admin);
check($r['status'] === 303 && request('GET')['json']['entries'][0]['name'] === 'Kind', 'rename');
$r = $post(['action' => 'rename', 'id' => $rude, 'name' => '', 'csrf' => $csrf], $admin);
check($r['status'] === 422, 'empty rename');
$r = $post(['action' => 'delete', 'id' => $rude, 'csrf' => $csrf], $admin);
check($r['status'] === 303 && count(request('GET')['json']['entries']) === 1, 'delete');
check(!$redis->exists('test:ip:' . $rude) && !$redis->exists('test:entry:' . $rude), 'deleted data left');
$post(['action' => 'logout', 'csrf' => $csrf], $admin);
check(!str_contains(request('GET', '/admin/', null, $admin)['body'], '&lt;b&gt;'), 'still signed in');

// Guessing: one wrong attempt has been made already
$r = request('GET', '/admin/');
$cookie = $r['cookie'];
preg_match('/name="csrf" value="([0-9a-f]+)"/', $r['body'], $m);
$redis->del($redis->keys('test:login:*') ?: ['none']);
for ($i = 0; $i < 5; $i++) {
    $post(['action' => 'login', 'password' => 'no', 'csrf' => $m[1]], $cookie);
}
$r = $post(['action' => 'login', 'password' => 'secret', 'csrf' => $m[1]], $cookie);
check($r['status'] === 429, 'sixth attempt allowed');

// Without Redis
proc_terminate($processes[0]);
usleep(300000);
$r = request('GET');
check($r['status'] === 503 && str_contains($r['headers'], 'Access-Control-Allow-Origin'), 'no 503 without Redis');

echo "$count checks, $failed failed\n";
exit($failed ? 1 : 0);
