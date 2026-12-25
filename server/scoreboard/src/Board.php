<?php

declare(strict_types=1);

require __DIR__ . '/../vendor/autoload.php';

/** The leaderboard in Redis. */
final class Board
{
    public const SHOWN = 10;
    public const KEPT = 1000;
    public const NAME_LENGTH = 10;
    public const POINTS_PER_LEVEL = 1000;
    public const ADDRESS_SECONDS = 7 * 86400;
    public const RATE_LIMIT = 10;
    public const RATE_SECONDS = 600;
    public const LOGIN_LIMIT = 5;
    public const LOGIN_SECONDS = 900;
    private const RUN_SECONDS = 30 * 86400;

    /** Stores a run in one step, so parallel requests cannot get past the limit. */
    private const ADD = <<<'LUA'
        local p = ARGV[1]
        local seen = redis.call('GET', p .. 'run:' .. ARGV[2])
        if seen then return {'repeat', seen} end
        local rate = p .. 'rate:' .. ARGV[3]
        if tonumber(redis.call('GET', rate) or '0') >= tonumber(ARGV[9]) then return {'limited', ''} end
        -- Ids count down, so reading from the top lists the earlier of equal scores first.
        local id = string.format('%012.0f', 999999999999 - redis.call('INCR', p .. 'seq'))
        redis.call('HSET', p .. 'entry:' .. id, 'name', ARGV[4], 'score', ARGV[5], 'level', ARGV[6], 'time', ARGV[7])
        redis.call('ZADD', p .. 'scores', ARGV[5], id)
        redis.call('SET', p .. 'ip:' .. id, ARGV[8], 'EX', ARGV[11])
        redis.call('SET', p .. 'run:' .. ARGV[2], id, 'EX', ARGV[12])
        if redis.call('INCR', rate) == 1 then redis.call('EXPIRE', rate, ARGV[10]) end
        local over = redis.call('ZCARD', p .. 'scores') - tonumber(ARGV[13])
        if over > 0 then
            for _, old in ipairs(redis.call('ZRANGE', p .. 'scores', 0, over - 1)) do
                redis.call('ZREM', p .. 'scores', old)
                redis.call('DEL', p .. 'entry:' .. old, p .. 'ip:' .. old)
            end
        end
        return {'added', id}
        LUA;

    public readonly array $config;
    private Predis\Client $redis;
    private string $prefix;

    public function __construct()
    {
        $this->config = require(getenv('SCOREBOARD_CONFIG') ?: __DIR__ . '/../config.php');
        $this->redis = new Predis\Client($this->config['redis'], ['exceptions' => true]);
        $this->prefix = $this->config['prefix'];
    }

    /** Why a submission is refused, or null if it can be stored. */
    public static function problem(mixed $data): ?string
    {
        if (!is_array($data)) {
            return 'not a JSON object';
        }
        if (!is_string($data['run'] ?? null) || !preg_match('/^[A-Za-z0-9-]{16,64}$/D', $data['run'])) {
            return 'bad run id';
        }
        if (self::cleanName($data['name'] ?? null) === null) {
            return 'bad name';
        }
        $level = $data['level'] ?? null;
        if (!is_int($level) || $level < 1 || $level > 1000) {
            return 'bad level';
        }
        $score = $data['score'] ?? null;
        if (!is_int($score) || $score <= 0 || $score % 25 !== 0 || $score > ($level - 1) * self::POINTS_PER_LEVEL) {
            return 'impossible score';
        }
        return null;
    }

    /** The name without outer spaces, or null unless it is 1 to 10 printable characters. */
    public static function cleanName(mixed $name): ?string
    {
        if (!is_string($name) || preg_match('//u', $name) !== 1) {
            return null;
        }
        $name = trim($name);
        $length = preg_match_all('/./su', $name);
        if ($length < 1 || $length > self::NAME_LENGTH || preg_match('/\p{C}/u', $name)) {
            return null;
        }
        return $name;
    }

    /**
     * Stores a checked submission.
     *
     * @return array{0: 'added'|'repeat'|'limited', 1: string} what happened, and the entry's id
     */
    public function add(array $data, string $address): array
    {
        return $this->redis->eval(
            self::ADD, 0,
            $this->prefix, $data['run'], $this->hash($address), self::cleanName($data['name']),
            $data['score'], $data['level'], time(), $address,
            self::RATE_LIMIT, self::RATE_SECONDS, self::ADDRESS_SECONDS, self::RUN_SECONDS, self::KEPT
        );
    }

    /** Place among the shown entries, or null. */
    public function rank(string $id): ?int
    {
        $rank = $this->redis->zrevrank($this->prefix . 'scores', $id);
        return $rank !== null && $rank < self::SHOWN ? $rank + 1 : null;
    }

    /** @return list<array{name: string, score: int, level: int}> */
    public function top(): array
    {
        return array_map(
            fn (array $e) => ['name' => $e['name'], 'score' => $e['score'], 'level' => $e['level']],
            $this->entries(self::SHOWN)
        );
    }

    /** Highest first, with id, time and the address while it is kept. */
    public function entries(int $limit = self::KEPT): array
    {
        $list = [];
        foreach ($this->redis->zrevrange($this->prefix . 'scores', 0, $limit - 1) as $id) {
            $entry = $this->redis->hgetall($this->prefix . 'entry:' . $id);
            if (!$entry) {
                continue;
            }
            $list[] = [
                'id' => (string) $id,
                'name' => $entry['name'],
                'score' => (int) $entry['score'],
                'level' => (int) $entry['level'],
                'time' => (int) $entry['time'],
                'address' => $this->redis->get($this->prefix . 'ip:' . $id),
            ];
        }
        return $list;
    }

    public function rename(string $id, string $name): bool
    {
        $clean = self::cleanName($name);
        if ($clean === null || !$this->redis->exists($this->prefix . 'entry:' . $id)) {
            return false;
        }
        $this->redis->hset($this->prefix . 'entry:' . $id, 'name', $clean);
        return true;
    }

    public function delete(string $id): void
    {
        $this->redis->zrem($this->prefix . 'scores', $id);
        $this->redis->del([$this->prefix . 'entry:' . $id, $this->prefix . 'ip:' . $id]);
    }

    public function loginBlocked(string $address): bool
    {
        return (int) $this->redis->get($this->prefix . 'login:' . $this->hash($address)) >= self::LOGIN_LIMIT;
    }

    public function loginFailed(string $address): void
    {
        $key = $this->prefix . 'login:' . $this->hash($address);
        if ($this->redis->incr($key) === 1) {
            $this->redis->expire($key, self::LOGIN_SECONDS);
        }
    }

    private function hash(string $address): string
    {
        return hash_hmac('sha256', $address, $this->config['salt']);
    }
}
