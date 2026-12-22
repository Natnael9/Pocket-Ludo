// Only the Vercel distribution caches its assets. Native and PC hosts serve their own guest client.
const fs = require('node:fs')
const {createHash} = require('node:crypto')
const root = 'public/'
const source = 'mobile/tool/pwa/'
const read = path => fs.readFileSync(path, 'utf8')
const build = process.argv.includes('--build')
const index = root + 'index.html'
const head = read(source + 'head.html')
if (build && !read(index).includes(head)) {
  fs.writeFileSync(index, read(index).replace('</head>', head + '</head>'))
}
if (!read(index).includes(head)) throw Error('Install metadata missing')
const files = [
  'index.html', 'flutter_bootstrap.js', 'main.dart.js', 'manifest.webmanifest',
  'icon-180.png', 'icon-192.png', 'icon-512.png',
  'pair.js', 'qr.js', 'qr-licenses.txt',
  'canvaskit/canvaskit.js', 'canvaskit/canvaskit.wasm',
  ...fs.readdirSync(root + 'assets', {recursive:true})
    .map(name => 'assets/' + name.replaceAll('\\', '/'))
    .filter(name => fs.statSync(root + name).isFile()).sort()
]
const hash = createHash('sha256')
for (const name of files) {
  const data = fs.readFileSync(root + name)
  if (!data.length) throw Error('Empty asset ' + name)
  hash.update(name).update(data)
}
const worker = read(source + 'worker.js')
  .replace('__VERSION__', hash.digest('hex').slice(0, 16))
  .replace('__FILES__', JSON.stringify(files.map(name => '/' + name)))
if (build) fs.writeFileSync(root + 'sw.js', worker)
if (worker !== read(root + 'sw.js')) throw Error('Run node server/verify.cjs --build')
if (fs.existsSync('api/rooms.js') || read(root + 'main.dart.js').includes('/api/rooms')) {
  throw Error('Online rooms must stay disabled for this release')
}
console.log('Offline bundle verified with ' + files.length + ' files.')
