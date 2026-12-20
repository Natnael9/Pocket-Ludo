// A room is one versioned record. Compare and replace inside Redis so two
// simultaneous joins or rolls cannot both commit against the same state.
const compareAndSet = `
local previous = redis.call('GET',KEYS[1]) or ''
if previous ~= ARGV[1] then return 0 end
if ARGV[2] == '' then
  redis.call('DEL',KEYS[1])
else
  redis.call('SET',KEYS[1],ARGV[2],'EX',120)
end
if ARGV[3] == '1' then
  redis.call('ZADD',KEYS[2],ARGV[4],KEYS[1])
else
  redis.call('ZREM',KEYS[2],KEYS[1])
end
redis.call('ZREMRANGEBYSCORE',KEYS[2],'-inf',tonumber(ARGV[4])-120000)
return 1`

const index = '{pocket-ludo}:lobbies'
const key = id => '{pocket-ludo}:room:' + id

async function redis(...command) {
  const url = process.env.UPSTASH_REDIS_REST_URL || process.env.KV_REST_API_URL
  const token = process.env.UPSTASH_REDIS_REST_TOKEN || process.env.KV_REST_API_TOKEN
  if (!url || !token) throw new Error('Missing room store')
  const response = await fetch(url, {
    method: 'POST',
    headers: { Authorization: 'Bearer ' + token, 'Content-Type': 'application/json' },
    body: JSON.stringify(command), signal: AbortSignal.timeout(4500)
  })
  if (!response.ok) throw new Error('Room store unavailable')
  const data = await response.json()
  if (data.error) throw new Error('Room store rejected a command')
  return data.result
}

module.exports = {
  get: id => redis('GET', key(id)),
  async list(now) {
    const ids = await redis('ZREVRANGEBYSCORE', index, '+inf', now - 120000, 'LIMIT', 0, 60)
    return ids.length ? redis('MGET', ...ids) : []
  },
  async save(id, previous, room, now) {
    const visible = room && !room.frames.length && room.players.length < 4
    return await redis('EVAL', compareAndSet, 2, key(id), index, previous || '',
      room ? JSON.stringify(room) : '', visible ? '1' : '0', now) === 1
  }
}
