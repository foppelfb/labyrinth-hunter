# Tasks

## 1. Service

- [x] 1.1 Set up `server/scoreboard/` (Composer with Predis, `config.example.php`, `.gdignore`, gitignored `config.php` and `vendor/`) and a test script that starts a throwaway `redis-server` and `php -S`; verify it runs with no tests failing.
- [x] 1.2 Implement reading and submitting with validation, repeat detection, trimming and CORS; verify tests for the order of equal scores, each refusal, a repeat and the `OPTIONS` answer.
- [x] 1.3 Add the submission limit and the 7-day address record; verify the 11th submission is refused, a read or refused submission stores nothing about the address, the record expires after 7 days and goes when its entry is deleted.

## 2. Admin

- [x] 2.1 Add the password login with its attempt limit; verify tests for no session, wrong password, the sixth attempt and the cookie flags.
- [x] 2.2 Add list (with the address while kept), rename and delete with CSRF tokens and escaped output; verify tests for each, a missing token and a name containing markup.
- [x] 2.3 Write `server/scoreboard/README.md` (layout, creating the password hash, web server mapping, Redis persistence and backup age, access logging off or anonymised for the path, HTTPS); verify by following it on a clean local copy.

## 3. Game

- [x] 3.1 Save the Konami flag with the run in `progress.gd`; verify tests for reopening mid-run and for clearing it on a new run.
- [x] 3.2 Add `scripts/online_board.gd` and `online_url`, disabled in the test runner; verify tests for a good answer, a bad body, an error status and a timeout.
- [x] 3.3 Send finished runs and show the publishing and retention notice; verify a 1280×720 screenshot and tests for Enter, leaving without a name (nothing sent), a Konami run and sending only once.
- [x] 3.4 Add "Don't record my score" to the name entry screen; verify tests that the run is on no board, a pushed-off entry returns, nothing is sent, the best score stays and R then starts a new run.
- [x] 3.5 Show the online board on the game over and start screens with the local fallback; verify tests for both, and screenshots at 1280×720.
- [x] 3.6 Exclude `server/*` from the export presets and add it to the check in `tools/package_web.sh`; verify the script passes and the pack holds no server file.
- [x] 3.7 Update `README.md` and remove the `TODO: online scoreboard`; verify `grep -rn "TODO: online" scripts README.md` finds nothing.

## 4. Integration

- [x] 4.1 Run the game against the local service: die, enter a name, delete the entry in the admin, then stop the service and die again; verify each matches the specs.
- [x] 4.2 Deploy to `https://foppel.de/maze/scoreboard/` (needs the owner's server access) and submit a run from the web build on itch.io; verify it appears, with no CORS error in the browser console, and survives a Redis restart, and that the server logs hold no readable address for the path.
