# Design

## Context

- `progress.gd` keeps the run and the local top 10 in `user://progress.cfg`; `_add_to_board` carries the `TODO: online scoreboard`.
- `scoreboard.gd` (game over) and `start_screen.gd` share `fill_table`.
- The web build is served from another origin (itch.io) than the service.
- foppel.de runs PHP and Redis. Its web server, PHP version and Redis setup have not been inspected; PHP 8.1 or newer is assumed.

## Goals / Non-Goals

**Goals:** a shared top 10 that costs nothing when it is down, and can be moderated.

**Non-Goals:** real cheat protection, user accounts, several admins, per-period boards, resending runs that failed to send, uploading old local entries, automatic deployment.

## Decisions

**Layout.** `server/scoreboard/` holds `public/` (mapped to `/maze/scoreboard/`), `src/`, `config.example.php`, `tests/` and a README. `config.php` (password hash, Redis connection, key prefix, salt) sits outside `public/` and is gitignored. A `.gdignore` keeps Godot out; export presets exclude `server/*`.

**API.** One URL, so no rewrite rules are needed. The trailing slash matters.

| Request | Body | Answer |
|---|---|---|
| `GET /maze/scoreboard/` | | `{"entries":[{"name","score","level"}]}` |
| `POST /maze/scoreboard/` | `{"run","name","score","level"}` | 201 `{"rank":n or null,"entries":[…]}`; 200 for a repeat; 422 invalid; 429 limited |
| `OPTIONS` | | 204 with CORS headers |

`run` is a random id made when the run ends, which makes a repeat harmless. CORS allows any origin: the data is public and no cookies are involved. itch.io's origin is not stable enough to list.

**Redis.** Predis through Composer, because it needs no PHP extension (the development machine has no phpredis). Keys under a configurable prefix:

- sorted set `scores`: entry id by score. Ids are zero-padded *descending* sequence numbers, so reading in reverse order puts the earlier of equal scores first.
- hash `entry:<id>`: name, score, level, time.
- `run:<run>`: marks a submitted run.
- `ip:<id>`: the address of an accepted score, expiring after 7 days, removed with its entry.
- `rate:<hash>`: accepted submissions per salted address hash, expiring after 10 minutes. Raised only on acceptance, so refused requests leave nothing behind and the notice stays true. The trade-off is that refused requests are not limited; they are cheap to reject.
- `login:<hash>`: failed admin sign-ins, expiring after 15 minutes. This concerns only people trying the admin password, not players.

The set is trimmed to the best 1000.

**Admin.** `public/admin/index.php`: `password_verify` against the configured hash, session cookie `Secure`, `HttpOnly`, `SameSite=Strict`, a CSRF token on every form, all output through `htmlspecialchars`. No framework.

**Game.** A new `scripts/online_board.gd` node wraps `HTTPRequest` with a 5 s timeout and signals the entries or a failure. The URL is `online_url` in `GameConfig`; empty turns it off, which the test runner does so tests never use the network. Tests feed responses to the parsing directly.

**Konami flag.** `progress.gd` saves `cheated` with the run and clears it in `new_run`.

**Notice.** A wrapped label under the name field, shown with it.

**When to send.** Only on Enter. Leaving the screen any other way sends nothing. The request node must outlive a scene reload, so it is attached to the tree root.

**Declining.** A "Don't record my score" button under the name field, reachable with the mouse or Tab; Esc already opens the pause menu. `progress.gd` removes the new entry and restores the one it pushed off, which `die()` therefore has to remember. `best` is not touched: it is not a leaderboard entry and never leaves the computer.

**Which runs.** Only those that make the local top 10, which is when the name field exists. A run that does not has ten better ones on this computer and would rarely make the online top 10.

## Risks / Trade-offs

- [Anyone can post a made-up score] → validation, rate limit, admin delete. Accepted for a small game.
- [Redis loses the board on restart] → the deployment notes require AOF or RDB persistence and a check that it is on.
- [Offensive names are public until removed] → accepted by the owner; rename and delete in the admin.
- [A player who walks away is not on the online board] → intended: nothing is published without a confirmation.
- [The web server's access log records every address] → the deployment turns access logging off, or anonymises it, for `/maze/scoreboard/`. Without that the notice is not true. Error logs and hosting-provider logs need the same check.
- [Expired addresses linger in Redis files and backups] → AOF rewrite runs regularly; keep backups of the Redis data no longer than 7 days.
- [`progress.cfg` can be edited] → same as any made-up score.

## Migration Plan

1. Upload the service, create `config.php`, check `GET` and the admin over HTTPS.
2. Release the game build that points at it.

Rollback: remove the URL from `config/game.tres` or take the service offline; the game falls back to the local board. Older builds are unaffected.
