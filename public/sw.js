const prefix = 'pocket-ludo-'
const version = prefix + 'cdf72304191333e9'
const files = ["/index.html","/flutter_bootstrap.js","/main.dart.js","/manifest.webmanifest","/icon-180.png","/icon-192.png","/icon-512.png","/pair.js","/qr.js","/qr-licenses.txt","/canvaskit/canvaskit.js","/canvaskit/canvaskit.wasm","/assets/AssetManifest.bin","/assets/AssetManifest.bin.json","/assets/FontManifest.json","/assets/NOTICES","/assets/fonts/MaterialIcons-Regular.otf","/assets/fonts/Roboto-Bold.ttf","/assets/fonts/Roboto-Regular.ttf","/assets/fonts/Roboto_LICENSE.txt","/assets/shaders/ink_sparkle.frag","/assets/shaders/stretch_effect.frag","/assets/sounds/home.wav","/assets/sounds/move.wav","/assets/sounds/win.wav"]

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
