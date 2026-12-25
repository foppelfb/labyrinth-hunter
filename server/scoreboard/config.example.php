<?php
// Copy to config.php, next to this file and outside public/.
return [
    // Passed to Predis as it is. For a socket: ['scheme' => 'unix', 'path' => '/run/redis/redis.sock'].
    'redis' => ['host' => '127.0.0.1', 'port' => 6379],
    // Every key starts with this, so the Redis can be shared.
    'prefix' => 'maze:',
    // php -r 'echo password_hash("your password", PASSWORD_DEFAULT), "\n";'
    'admin_password_hash' => '',
    // Any long random text: php -r 'echo bin2hex(random_bytes(32)), "\n";'
    'salt' => '',
];
