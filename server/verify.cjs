const {statSync} = require('node:fs')
const {execFileSync} = require('node:child_process')

for (const path of [
  'index.html', 'flutter_bootstrap.js', 'main.dart.js',
  'canvaskit/canvaskit.js', 'canvaskit/canvaskit.wasm',
  'assets/AssetManifest.bin.json', 'assets/FontManifest.json',
  'assets/fonts/MaterialIcons-Regular.otf', 'assets/fonts/Roboto-Regular.ttf'
]) {
  if (!statSync('public/' + path).size) throw new Error('Empty asset ' + path)
}
execFileSync(process.execPath, ['server/match.test.cjs'], {stdio:'inherit'})
const env = process.env
if (!(env.UPSTASH_REDIS_REST_URL || env.KV_REST_API_URL) ||
    !(env.UPSTASH_REDIS_REST_TOKEN || env.KV_REST_API_TOKEN)) {
  console.warn('Online rooms need an Upstash Redis REST URL and token. Solo and local games are available.')
}
