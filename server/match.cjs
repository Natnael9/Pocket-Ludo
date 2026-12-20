const {randomInt, randomUUID} = require('node:crypto')
globalThis.self ??= globalThis
require('./engine.cjs')
const engine = data => JSON.parse(globalThis.pocketLudo(JSON.stringify(data)))

class RoomError extends Error {}
function check(valid) {
  if (!valid) throw new RoomError()
}
function player(data, now) {
  check(Number.isInteger(data.color) && data.color >= 0 && data.color < 4)
  check(typeof data.name === 'string' && data.name.trim() &&
    /^[\p{L}\p{M}\p{N} ’'_-]{1,20}$/u.test(data.name))
  return {name: data.name.trim(), color: data.color, token: randomUUID(), seen: now}
}
const colors = room => room.players.map(p => p.color)
function view(room, seat, since) {
  return {
    id: room.id, revision: room.revision, seat, count: room.players.length,
    token: room.players[seat].token, locked: room.locked,
    ...(seat === 0 ? {code: room.code} : {}),
    names: room.players.map(p => p.name), colors: colors(room),
    frames: room.frames.filter(frame => frame.version > since)
  }
}
function move(room, seat, version, action, now) {
  const next = engine({state: room.frames.at(-1), seat, version, action})
  check(next)
  room.frames.push(next)
  room.frames = room.frames.slice(-16)
  room.forcedAt = next.forced == null ? null : now + 1050
}

async function execute(store, data, now = Date.now()) {
  const {op, id, token} = data
  const since = Number.isInteger(data.since) ? data.since : -1
  if (op === 'list') {
    const result = {}
    for (const value of await store.list(now)) {
      if (!value) continue
      const r = JSON.parse(value)
      if (r.frames.length || r.players.length >= 4 || now - r.players[0].seen > 60000) continue
      result[r.id] = {name: r.players[0].name, locked: r.locked, taken: colors(r)}
    }
    return result
  }
  if (op === 'host') {
    const room = {id: randomUUID(), code: String(randomInt(100000,1000000)), locked: true,
      revision: 0, players: [player(data,now)], frames: []}
    check(await store.save(room.id, null, room, now))
    return view(room,0,-1)
  }
  check(typeof id === 'string' && /^[0-9a-f-]{36}$/.test(id))
  for (let attempt = 0; attempt < 5; attempt++) {
    const raw = await store.get(id)
    check(raw)
    const room = JSON.parse(raw)
    check(now - room.players[0].seen < 120000)
    if (room.frames.length && room.frames.at(-1).winner < 0) {
      check(room.players.every(p => now - p.seen < 120000))
    }
    const oldCount = room.players.length
    if (!room.frames.length) {
      room.players = room.players.filter((p,i) => !i || now-p.seen < 60000)
    }
    let changed = room.players.length !== oldCount
    let seat = room.players.findIndex(p => p.token === token)
    if (op === 'join') {
      check(!room.frames.length && room.players.length < 4 && !colors(room).includes(data.color))
      check(!room.locked || room.code === data.pin)
      seat = room.players.push(player(data,now))-1
      changed = true
    }
    check(seat >= 0)
    if (op === 'leave') {
      if (!seat || room.frames.length) {
        if (await store.save(id,raw,null,now)) return {}
        continue
      }
      room.players.splice(seat,1)
      room.revision++
      if (await store.save(id,raw,room,now)) return {}
      continue
    }
    const heartbeat = now - room.players[seat].seen >= 15000
    room.players[seat].seen = now
    if (op === 'start') {
      check(!seat && !room.frames.length && room.players.length >= 2)
      room.frames.push(engine({colors: colors(room)}))
      changed = true
    } else if (op === 'lock') {
      check(!seat && !room.frames.length && typeof data.locked === 'boolean')
      room.locked = data.locked
      changed = true
    } else if (op === 'play') {
      check(room.frames.length && !room.forcedAt && Number.isInteger(data.action) &&
        data.action >= -1 && data.action <= 3 && Number.isInteger(data.version))
      move(room,seat,data.version,data.action,now)
      changed = true
    } else if (op === 'poll' && room.forcedAt && now >= room.forcedAt) {
      const last = room.frames.at(-1)
      move(room,last.turn,last.version,last.forced,now)
      changed = true
    } else check(op === 'join' || op === 'poll')
    if (changed) room.revision++
    if ((changed || heartbeat) && !await store.save(id,raw,room,now)) continue
    return view(room,seat,since)
  }
  throw new RoomError()
}

module.exports = {execute, RoomError}
