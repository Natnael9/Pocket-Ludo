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
class Discovery {
  final _seen = <String, ({DateTime time, bool locked})>{};
  RawDatagramSocket? _socket;
  Timer? _expiry;
  bool _closed = false;
  Map<String, bool> get rooms => {
    for (final e in _seen.entries) e.key: e.value.locked,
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
        if (message != 'pocket-ludo-1' && message != 'pocket-ludo-open') return;
        final address = packet.address.address;
        final locked = message == 'pocket-ludo-1';
        final previous = _seen[address];
        _seen[address] = (time: DateTime.now(), locked: locked);
        if (previous?.locked != locked) changed();
      }, onError: (_) {});
      _expiry = Timer.periodic(const Duration(seconds: 1), (_) {
        final old = _seen.length;
        _seen.removeWhere(
          (_, v) => DateTime.now().difference(v.time).inSeconds >= 4,
        );
        if (old != _seen.length) changed();
      });
    } on SocketException {
      /* Direct addresses still work without UDP. */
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
  LanServer({required this.asset, this.desktop = false, this.onState});
  final Future<Uint8List> Function(String) asset;
  final bool desktop;
  final void Function(Packet)? onState;
  HttpServer? _http;
  RawDatagramSocket? _socket;
  WebSocket? _owner;
  final _peers = <WebSocket>[];
  final _scans = <WebSocket>{};
  final _discovery = Discovery();
  final addresses = <String>[];
  Timer? _beacon, _forced;
  Game? _game;
  bool _closed = false, locked = true;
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
    locked = true;
    _beacon = Timer.periodic(const Duration(seconds: 1), (_) => _advertise());
    _publish();
  }

  void _advertise() {
    if (!_open) return;
    try {
      _socket?.send(
        utf8.encode(locked ? 'pocket-ludo-1' : 'pocket-ludo-open'),
        InternetAddress('255.255.255.255'),
        port,
      );
    } on SocketException {
      /* No usable broadcast interface. */
    }
  }

  void _sendRooms(WebSocket ws) {
    final rooms = <String, bool>{};
    if (desktop && _localScans.contains(ws)) {
      rooms
        ..addAll(_discovery.rooms)
        ..removeWhere((ip, _) => addresses.contains(ip));
    }
    // An empty key means the same address that served this browser client.
    if (_open) rooms[''] = locked;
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
    final guest =
        path == '/play/${locked ? code : "open"}' &&
        _open &&
        (origins == null || same || pcOrigin);
    if (!WebSocketTransformer.isUpgradeRequest(request) ||
        !(host || scan || guest)) {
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
        (guest && (!_open || path != '/play/${locked ? code : "open"}'))) {
      await ws.close(1008, 'Room unavailable');
      return;
    }
    ws.pingInterval = const Duration(seconds: 8);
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
      _owner = ws;
      await _interfaces();
    } else {
      _peers.add(ws);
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
    if (!_peers.remove(ws) || _closed) return;
    if (_game != null) {
      if (_game!.winner >= 0) return;
      _error = 'A player disconnected. Return to the menu to start again.';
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
    _game = Game(count);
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
      'count': count,
      'game': _game?.snapshot(),
      'error': _error,
      'locked': locked,
    };
    final owner = <String, dynamic>{
      ...state,
      'seat': 0,
      'code': code,
      'addresses': addresses,
    };
    onState?.call(owner);
    _owner?.add(jsonEncode(owner));
    for (int i = 0; i < _peers.length; i++) {
      _peers[i].add(jsonEncode({...state, 'seat': i + 1}));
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
      ws.close();
    }
    _peers.clear();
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
