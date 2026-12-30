import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'game.dart';

const port = 41862;
typedef Packet = Map<String, dynamic>;

Packet decode(dynamic raw) {
  if (raw is! String || raw.length > 4096) return {};
  try {
    final value = jsonDecode(raw);
    if (value is Packet) return value;
  } on FormatException {
    return {};
  }
  return {};
}

// Only the sender address is used. Broadcast packets never carry a room code.
class Listing {
  const Listing(this.name, this.locked, this.taken);
  final String name;
  final bool locked;
  final List<int> taken;
  Packet toJson() => {'name': name, 'locked': locked, 'taken': taken};
  static Listing? parse(dynamic data) {
    if (data is bool) return Listing('Nobbie', data, const []);
    if (data is! Map || data['locked'] is! bool || data['taken'] is! List) {
      return null;
    }
    final taken = (data['taken'] as List)
        .whereType<int>()
        .where((i) => i >= 0 && i < 4)
        .toList();
    return Listing(playerName(data['name']), data['locked'], taken);
  }
}

class Discovery {
  final _seen = <String, ({DateTime time, Listing listing})>{};
  RawDatagramSocket? _socket;
  Timer? _expiry;
  bool _closed = false;
  bool failed = false;
  Map<String, Listing> get rooms => {
    for (final e in _seen.entries) e.key: e.value.listing,
  };
  Future<void> listen(void Function() changed) async {
    try {
      final socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        port,
      );
      if (_closed) {
        socket.close();
        return;
      }
      _socket = socket;
      socket.listen((event) {
        if (event != RawSocketEvent.read) return;
        final packet = socket.receive();
        if (packet == null) return;
        final message = utf8.decode(packet.data, allowMalformed: true);
        final info = message == 'pocket-ludo-1' || message == 'pocket-ludo-open'
            ? Listing('Nobbie', message == 'pocket-ludo-1', const [])
            : message.startsWith('ludo2:')
            ? Listing.parse(decode(message.substring(6)))
            : null;
        if (info == null) return;
        final address = packet.address.address;
        final previous = _seen[address]?.listing;
        _seen[address] = (time: DateTime.now(), listing: info);
        if (jsonEncode(previous) != jsonEncode(info)) changed();
      }, onError: (_) {});
      _expiry = Timer.periodic(const Duration(seconds: 1), (_) {
        final old = _seen.length;
        _seen.removeWhere(
          (_, v) => DateTime.now().difference(v.time).inSeconds >= 4,
        );
        if (old != _seen.length) changed();
      });
    } on SocketException {
      if (!_closed) {
        failed = true;
        changed();
      }
    }
  }

  void close() {
    _closed = true;
    _expiry?.cancel();
    _socket?.close();
  }
}

// One authoritative match, shared by the phone host and the PC launcher.
class LanServer {
  LanServer({
    required this.asset,
    this.desktop = false,
    this.onState,
    this.ownerName = "Nobbie",
    this.ownerColor = 0,
  });
  final Future<Uint8List> Function(String) asset;
  String ownerName;
  int ownerColor;
  final _players = <WebSocket, ({String name, int color})>{};
  List<int> get _colors => [
    ownerColor,
    for (final peer in _peers) _players[peer]!.color,
  ];
  Listing get listing => Listing(ownerName, locked, _colors);
  final bool desktop;
  final void Function(Packet)? onState;
  HttpServer? _http;
  RawDatagramSocket? _socket;
  WebSocket? _owner;
  final _tickets = <WebSocket, String>{};
  final _away = <WebSocket, Timer>{};
  final _peers = <WebSocket>[];
  final _scans = <WebSocket>{};
  final _discovery = Discovery();
  final addresses = <String>[];
  Timer? _beacon, _forced;
  Game? _game;
  bool _closed = false, locked = false;
  String? _error;
  String code = '';
  bool get _hosting => !_closed && (!desktop || _owner != null);
  bool get _open => _hosting && _game == null && _peers.length < 3;
  int get count => 1 + _peers.length;

  Future<void> _interfaces() async {
    final nets = await NetworkInterface.list(type: InternetAddressType.IPv4);
    addresses.clear();
    for (final net in nets) {
      if (RegExp(r'^(docker|br-|veth|virbr)').hasMatch(net.name)) continue;
      addresses.addAll(net.addresses.map((a) => a.address));
    }
  }

  Future<void> listen() async {
    await _interfaces();
    if (_closed) return;
    final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    if (_closed) {
      await server.close(force: true);
      return;
    }
    _http = server;
    server.listen(_accept);
    if (desktop) await _discovery.listen(_broadcastRooms);
    if (_closed) return;
    try {
      final udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      if (_closed) {
        udp.close();
        return;
      }
      _socket = udp;
      udp.broadcastEnabled = true;
      udp.listen((_) {}, onError: (_) {});
    } on SocketException {
      /* Discovery is optional. */
    }
    if (!desktop) _begin();
  }

  void _begin() {
    code = (100000 + Random.secure().nextInt(900000)).toString();
    locked = false;
    _beacon = Timer.periodic(const Duration(seconds: 1), (_) => _advertise());
    _publish();
  }

  void _advertise() {
    if (!_open) return;
    try {
      _socket?.send(
        utf8.encode('ludo2:${jsonEncode(listing)}'),
        InternetAddress('255.255.255.255'),
        port,
      );
    } on SocketException {
      /* No usable broadcast interface. */
    }
  }

  void _sendRooms(WebSocket ws) {
    final rooms = <String, Listing>{};
    if (desktop && _localScans.contains(ws)) {
      rooms
        ..addAll(_discovery.rooms)
        ..removeWhere((ip, _) => addresses.contains(ip));
    }
    // An empty key means the same address that served this browser client.
    if (_open) rooms[''] = listing;
    ws.add(jsonEncode(rooms));
  }

  final _localScans = <WebSocket>{};
  void _broadcastRooms() {
    for (final ws in _scans) {
      _sendRooms(ws);
    }
  }

  // The build packs the guest site in a flat, private asset directory.
  // No request can read arbitrary files or application assets outside it.
  Future<void> _sendAsset(HttpRequest request) async {
    final response = request.response;
    final path = request.uri.path == '/'
        ? 'index.html'
        : request.uri.path.substring(1);
    try {
      if (!RegExp(r'^[a-zA-Z0-9_./-]+$').hasMatch(path) ||
          path.contains('..')) {
        response.statusCode = 404;
        return;
      }
      final data = await asset('browser/${path.replaceAll("/", "__")}');
      response.headers.set('Content-Type', switch (path.split('.').last) {
        'html' => 'text/html; charset=utf-8',
        'js' => 'text/javascript; charset=utf-8',
        'json' => 'application/json',
        'wasm' => 'application/wasm',
        'wav' => 'audio/wav',
        'ttf' => 'font/ttf',
        'otf' => 'font/otf',
        _ => 'application/octet-stream',
      });
      response.headers.set('Cache-Control', 'no-store');
      response.headers.set('X-Frame-Options', 'DENY');
      response.contentLength = data.lengthInBytes;
      response.add(data);
    } catch (_) {
      response.statusCode = 404;
    } finally {
      await response.close();
    }
  }

  Future<void> _accept(HttpRequest request) async {
    final local = request.requestedUri.host;
    final loopback =
        request.connectionInfo?.remoteAddress.isLoopback == true &&
        (local == '127.0.0.1' || local == 'localhost');
    final path = request.uri.path;
    final origins = request.headers['origin'];
    final origin = origins?.length == 1 ? origins!.first : '';
    final pcOrigin =
        origin == 'http://127.0.0.1:$port' ||
        origin == 'http://localhost:$port';
    final same =
        origin == 'http://$local:$port' &&
        (loopback || addresses.contains(local));
    if (request.method == 'GET' &&
        !WebSocketTransformer.isUpgradeRequest(request)) {
      if (loopback || _hosting || addresses.contains(local)) {
        await _sendAsset(request);
        return;
      }
    }
    final host =
        path == '/host' && desktop && loopback && same && _owner == null;
    final scan = path == '/scan' && same;
    final requested = int.tryParse(request.uri.queryParameters['color'] ?? '');
    final selectedName = playerName(request.uri.queryParameters['name']);
    final valid = requested == null || (requested >= 0 && requested < 4);
    // A private per-seat ticket restores a guest without reopening the lobby.
    final ticket = request.uri.queryParameters['resume'];
    final previous =
        path == '/resume' &&
            (origins == null || same || pcOrigin) &&
            _game != null &&
            _error == null
        ? _peers
              .where((peer) => _tickets[peer] == ticket && ticket != null)
              .firstOrNull
        : null;
    final guest =
        valid &&
        (requested == null || !_colors.contains(requested)) &&
        path == '/play/${locked ? code : "open"}' &&
        _open &&
        (origins == null || same || pcOrigin);
    if (!valid ||
        !WebSocketTransformer.isUpgradeRequest(request) ||
        !(host || scan || guest || previous != null)) {
      request.response.statusCode = 403;
      await request.response.close();
      return;
    }
    WebSocket ws;
    try {
      ws = await WebSocketTransformer.upgrade(request);
    } catch (_) {
      return;
    }
    if (_closed ||
        (host && _owner != null) ||
        (previous != null && (!_peers.contains(previous) || _error != null)) ||
        (guest && (!_open || path != '/play/${locked ? code : "open"}'))) {
      await ws.close(1008, 'Room unavailable');
      return;
    }
    ws.pingInterval = const Duration(seconds: 30);
    if (scan) {
      _scans.add(ws);
      if (loopback) _localScans.add(ws);
      void remove() {
        _scans.remove(ws);
        _localScans.remove(ws);
      }

      ws.listen((_) {}, onDone: remove, onError: (_) => remove());
      _sendRooms(ws);
      return;
    }
    if (host) {
      ownerName = selectedName;
      ownerColor = requested ?? 0;
      _owner = ws;
      await _interfaces();
    } else if (previous != null) {
      _away.remove(previous)?.cancel();
      _peers[_peers.indexOf(previous)] = ws;
      _players[ws] = _players.remove(previous)!;
      _tickets[ws] = _tickets.remove(previous)!;
      previous.close();
    } else {
      final free = [
        for (int c in [2, 1, 3, 0])
          if (!_colors.contains(c)) c,
      ];
      if (free.isEmpty || (requested != null && !free.contains(requested))) {
        await ws.close(1008, 'Color taken');
        return;
      }
      _players[ws] = (name: selectedName, color: requested ?? free.first);
      _peers.add(ws);
      final random = Random.secure();
      _tickets[ws] = base64Url.encode(
        List.generate(24, (_) => random.nextInt(256)),
      );
    }
    ws.listen(
      (raw) {
        final msg = decode(raw);
        if (ws == _owner) {
          if (msg['start'] == true) {
            start();
            return;
          }
          if (msg['locked'] is bool) {
            setLocked(msg['locked']);
            return;
          }
        }
        final seat = ws == _owner ? 0 : _peers.indexOf(ws) + 1;
        if ((seat > 0 || ws == _owner) &&
            msg['action'] is int &&
            msg['version'] is int) {
          play(seat, msg['version'], msg['action']);
        }
      },
      onDone: () => _lost(ws),
      onError: (_) => _lost(ws),
    );
    if (host) {
      _begin();
    } else {
      _publish();
    }
  }

  void _lost(WebSocket ws) {
    if (ws == _owner) {
      _end();
      return;
    }
    if (_closed || !_peers.contains(ws) || _away.containsKey(ws)) return;
    final game = _game;
    if (game == null) {
      _players.remove(ws);
      _tickets.remove(ws);
      _peers.remove(ws);
    } else {
      // Never shift seats during a match, even if a finisher leaves.
      final seat = _peers.indexOf(ws) + 1;
      if (game.finished || game.places.contains(seat)) return;
      if (ws.closeCode == 4000) {
        _error = 'A player left the match.';
      } else {
        _away[ws] = Timer(const Duration(minutes: 2), () {
          if (game.finished || game.places.contains(seat)) return;
          _error = 'A player could not reconnect.';
          _publish();
        });
      }
    }
    _publish();
  }

  void setLocked(bool value) {
    if (_game != null || !_hosting) return;
    locked = value;
    _publish();
  }

  void start() {
    if (!_hosting || count < 2 || _game != null) return;
    _beacon?.cancel();
    _game = Game(count, colors: _colors);
    _publish();
  }

  void play(int seat, int version, int action) {
    if (_hosting &&
        _error == null &&
        (_game?.act(seat, version, action) ?? false)) {
      _publish();
    }
  }

  void _publish() {
    final state = {
      'names': [ownerName, for (final peer in _peers) _players[peer]!.name],
      'colors': _colors,
      'count': count,
      'game': _game?.snapshot(),
      'error': _error,
      'away': [
        for (final peer in _away.keys)
          if (!_game!.places.contains(_peers.indexOf(peer) + 1))
            _players[peer]!.name,
      ],
      'locked': locked,
    };
    final owner = <String, dynamic>{
      ...state,
      'seat': 0,
      'code': code,
      if (desktop) 'addresses': addresses,
    };
    onState?.call(owner);
    _owner?.add(jsonEncode(owner));
    for (int i = 0; i < _peers.length; i++) {
      final peer = _peers[i];
      if (peer.readyState == WebSocket.open) {
        peer.add(
          jsonEncode({...state, 'seat': i + 1, 'ticket': _tickets[peer]}),
        );
      }
    }
    _broadcastRooms();
    _advertise();
    _forced?.cancel();
    final g = _game;
    final action = g?.forcedMove;
    if (g != null && action != null && _error == null) {
      final seat = g.turn, version = g.version;
      _forced = Timer(
        const Duration(milliseconds: 1050),
        () => play(seat, version, action),
      );
    }
  }

  void _end() {
    _beacon?.cancel();
    _forced?.cancel();
    _owner?.close();
    _owner = null;
    for (final ws in _peers) {
      // Distinguish host shutdown from a temporary interruption on the LAN.
      if (_game?.finished == false && ws.readyState == WebSocket.open) {
        ws.add(
          jsonEncode({
            'seat': _peers.indexOf(ws) + 1,
            'count': count,
            'error': 'The host ended the game.',
          }),
        );
      }
      ws.close();
    }
    for (final timer in _away.values) {
      timer.cancel();
    }
    _away.clear();
    _tickets.clear();
    _peers.clear();
    _players.clear();
    _game = null;
    _error = null;
    _broadcastRooms();
  }

  void close() {
    _closed = true;
    _end();
    _discovery.close();
    _socket?.close();
    for (final ws in _scans) {
      ws.close();
    }
    _http?.close(force: true);
  }
}
