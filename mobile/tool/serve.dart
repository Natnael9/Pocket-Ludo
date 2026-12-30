import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
// Keep the launcher runnable with the Dart SDK alone, before Flutter pub get.
// ignore: avoid_relative_lib_imports
import '../lib/lan.dart';

Future<void> main() async {
  // Use the checked-in web release so a PC needs Dart but no Flutter build.
  final root = File.fromUri(Platform.script).parent.parent;
  final site = Directory('${root.parent.path}/public');
  final index = File('${site.path}/index.html');
  if (!index.existsSync() || !File('${site.path}/main.dart.js').existsSync()) {
    stderr.writeln(
      'The Pocket Ludo public folder is missing. Check the project download.',
    );
    exitCode = 1;
    return;
  }
  // The offline worker belongs to the public site. LAN players should always
  // get the client supplied by the current host, even after an upgrade.
  final metadata = await File('${root.path}/tool/pwa/head.html').readAsString();
  final html = (await index.readAsString()).replaceFirst(metadata, '');
  final server = LanServer(
    desktop: true,
    asset: (name) {
      if (name == 'browser/index.html') {
        return Future.value(Uint8List.fromList(utf8.encode(html)));
      }
      final path = name.substring('browser/'.length).replaceAll('__', '/');
      return File('${site.path}/$path').readAsBytes();
    },
  );
  await server.listen();
  stdout.writeln('Open http://127.0.0.1:$port/ and select Host game.');
  for (final ip in server.addresses) {
    stdout.writeln('Guest address while hosting: http://$ip:$port/');
  }
}
