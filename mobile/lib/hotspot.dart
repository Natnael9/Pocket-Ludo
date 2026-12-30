import 'lan.dart' show port;

export 'peer_stub.dart'
    if (dart.library.js_interop) 'peer_web.dart'
    show initialInvite, scanInvite, openPcLauncher;

// Only navigate to an explicit, local IPv4 host on the game port.
String? guestUrl(String input) {
  final match = RegExp(
    r'^(?:http://)?([0-9.]+)(?::41862)?/?$',
  ).firstMatch(input.trim());
  if (match == null) return null;
  final ip = match[1]!;
  final parts = ip.split('.');
  if (parts.length != 4 ||
      parts.any(
        (s) =>
            s.isEmpty ||
            s.length > 3 ||
            int.parse(s) > 255 ||
            int.parse(s).toString() != s,
      )) {
    return null;
  }
  final second = int.parse(parts[1]);
  if (parts[0] == '10' ||
      ip.startsWith('192.168.') ||
      (parts[0] == '172' && second >= 16 && second <= 31)) {
    return 'http://$ip:$port/';
  }
  return null;
}

String? inviteToken(String? invite, int pagePort) {
  if (pagePort != port || invite == null) return null;
  return RegExp(r'^join=(open|[0-9]{6})$').firstMatch(invite)?.group(1);
}

// Match exactly the URL printed by the host. Never open arbitrary scanned links.
({String address, String pin})? parseRoomQr(String text) {
  if (text.length > 64) return null;
  final uri = Uri.tryParse(text);
  if (uri == null || !uri.hasAuthority) return null;
  final base = guestUrl(uri.host);
  if (base == null || text != '$base#${uri.fragment}') return null;
  final token = inviteToken(uri.fragment, uri.port);
  if (token == null) return null;
  return (address: uri.host, pin: token == 'open' ? '' : token);
}
