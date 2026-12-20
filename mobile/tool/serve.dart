import 'dart:io';
import 'package:pocket_ludo/lan.dart';

Future<void> main() async {
  final root = File.fromUri(Platform.script).parent.parent;
  if (!File('${root.path}/browser/index.html').existsSync()) {
    stderr.writeln('Build the client with ./tool/build.sh first.');
    exitCode = 1;
    return;
  }
  final server = LanServer(
    desktop: true,
    asset: (name) => File('${root.path}/$name').readAsBytes(),
  );
  await server.listen();
  stdout.writeln('Open http://127.0.0.1:$port/ and select Host game.');
  for (final ip in server.addresses) {
    stdout.writeln('Guest address while hosting: http://$ip:$port/');
  }
}
