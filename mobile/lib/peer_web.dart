import 'dart:js_interop';
import 'package:web/web.dart' as web;

@JS('pocketInvite')
external String? get initialInvite;

@JS('scanPocketInvite')
external void scanInvite();

void openPcLauncher(int port) =>
    web.window.location.assign('http://127.0.0.1:$port/');
