const prefix = 'pocket-ludo-'
const version = prefix + '__VERSION__'
const files = __FILES__

self.addEventListener('install', event => {
  event.waitUntil(caches.open(version).then(cache =>
    cache.addAll(files.map(path => new Request(path, {cache: 'reload'})))
  ))
})

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key.startsWith(prefix) && key !== version) await caches.delete(key)
    }
    await self.clients.claim()
  })())
})

self.addEventListener('fetch', event => {
  const url = new URL(event.request.url)
  if (event.request.method !== 'GET' || url.origin !== self.location.origin) return
  const path = url.pathname === '/' ? '/index.html' : url.pathname
  if (!files.includes(path)) return
  event.respondWith((async () => {
    const cache = await caches.open(version)
    const cached = await cache.match(path)
    if (cached) return cached
    const response = await fetch(event.request)
    if (response.ok) await cache.put(path, response.clone())
    return response
  })())
})
