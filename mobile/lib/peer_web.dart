import 'dart:js_interop';

@JS('pocketInvite')
external String? get initialInvite;

@JS('scanPocketInvite')
external void scanInvite();
