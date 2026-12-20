import 'dart:io';

// Flutter includes only direct children of a declared asset directory.
// Mirror web paths with the same separator used by Room._sendAsset.
void main(List<String> args) {
  final assets = Directory('browser');
  if (args.single == 'prepare') {
    final backup = Directory('build/previous-browser');
    backup.createSync(recursive: true);
    for (final f in assets.listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      if (!name.startsWith('.')) f.renameSync('${backup.path}/$name');
    }
    return;
  }
  if (args.single != 'pack') throw ArgumentError('Expected prepare or pack');
  final site = Directory('build/web');
  final files = [
    'index.html',
    'flutter_bootstrap.js',
    'main.dart.js',
    'canvaskit/canvaskit.js',
    'canvaskit/canvaskit.wasm',
    for (final file in Directory(
      'build/web/assets',
    ).listSync(recursive: true).whereType<File>())
      if (!file.path.startsWith('build/web/assets/browser/'))
        file.path.substring(site.path.length + 1),
  ];
  for (final path in files) {
    final target = File("../public/$path");
    target.parent.createSync(recursive: true);
    File("${site.path}/$path").copySync(target.path);
    File(
      '${site.path}/$path',
    ).copySync('browser/${path.replaceAll('/', '__')}');
  }
}
