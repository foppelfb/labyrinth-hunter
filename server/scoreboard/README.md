# Leaderboard service

The online leaderboard of Labyrinth Hunter, served at `https://foppel.de/maze/scoreboard/`.
Needs PHP 8.1 or newer, Composer and Redis. No PHP Redis extension is needed.

    public/              what the web server shows
      index.php          GET the top 10, POST a finished run
      admin/index.php    rename and delete entries
    src/Board.php        the board in Redis
    config.php           your settings, never in git or under public/

## Install

1. Copy this folder to the server, somewhere outside the web root.
2. In it: `composer install --no-dev`
3. `cp config.example.php config.php`, then set:
   - `admin_password_hash`: `php -r 'echo password_hash("your password", PASSWORD_DEFAULT), "\n";'`
     (the command ends up in your shell history, so clear it or use a space in front)
   - `salt`: `php -r 'echo bin2hex(random_bytes(32)), "\n";'`
   - `redis` and `prefix` if the defaults do not suit
4. Serve `public/` at `/maze/scoreboard/`, over HTTPS only. The admin needs HTTPS to sign in.

Apache:

    Alias /maze/scoreboard/ /srv/scoreboard/public/
    <Directory /srv/scoreboard/public/>
        Require all granted
        DirectoryIndex index.php
    </Directory>

nginx (adjust the PHP socket). The first location is needed: `index` ignores `OPTIONS`, so
without it the browser's preflight gets a 405 and the web build cannot submit scores.

    location = /maze/scoreboard/ {
        access_log off;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME /srv/scoreboard/public/index.php;
        fastcgi_pass unix:/run/php/php-fpm.sock;
    }

    location ^~ /maze/scoreboard/ {
        alias /srv/scoreboard/public/;
        index index.php;
        access_log off;
        location ~ \.php$ {
            include fastcgi_params;
            fastcgi_param SCRIPT_FILENAME $request_filename;
            fastcgi_pass unix:/run/php/php-fpm.sock;
        }
    }

Behind a proxy or CDN, make sure `REMOTE_ADDR` is the player's address, or everybody
shares one submission limit and the recorded address is the proxy's.

## Logs: required

The game tells players that their address is recorded only when a score is accepted.
A normal access log breaks that promise. Turn it off for this path (nginx: as above;
Apache: `SetEnvIf Request_URI "^/maze/scoreboard/" nolog` and add `env=!nolog` to the
`CustomLog` line), or anonymise it. Check the error log and your hosting provider's logs too.

## Redis

- The board lives only in Redis. Turn persistence on (`appendonly yes`, or regular RDB
  saves) and check it: `redis-cli config get appendonly`.
- Addresses expire after 7 days. Keep Redis backups no longer than that, or they outlive
  the promise.
- All keys start with the configured `prefix`.

## Check it

    curl -i https://foppel.de/maze/scoreboard/             # 200, {"entries":[]}
    curl -i -X OPTIONS https://foppel.de/maze/scoreboard/  # 204 with Access-Control headers

Then sign in at `https://foppel.de/maze/scoreboard/admin/`.

## Test

    composer install
    php tests/run.php

Starts its own `redis-server` and `php -S` on free ports.
