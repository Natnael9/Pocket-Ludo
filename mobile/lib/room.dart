import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'game.dart';

const port = 41862;
typedef Packet = Map<String, dynamic>;

Packet decode(dynamic data) {
  if (data is! String || data.length > 4096) return {};
  try {
    final value = jsonDecode(data);
    if (value is Packet) return value;
  } on FormatException {
    return {};
  }
  return {};
}

class Room extends ChangeNotifier {
  HttpServer? _server;
  RawDatagramSocket? _beacon;
  Timer? _timer;
  final _peers = <WebSocket>[];
  WebSocket? _client;
  WebSocketChannel? _browser;
  bool browserReady = false;

  Game? _game;
  Packet? state;
  int seat = 0, count = 1;
  bool solo = false, closed = false;
  String? error;
  List<String> addresses = [];
  final code = (100000 + Random.secure().nextInt(900000)).toString();

  List<bool> bots = const [];
  bool get offline => bots.isNotEmpty;

  void single() {
    solo = true;
    local([false, true]);
  }

  void local(List<bool> seats) {
    if (seats.length < 2 || seats.length > 4 || seats.every((bot) => bot)) {
      throw ArgumentError('Choose 2–4 seats with at least one person.');
    }
    bots = List.unmodifiable(seats);
    count = bots.length;
    _game = Game(count);
    _publish();
  }

  Future<void> host() async {
    try {
      await rootBundle.load('browser/index.html');
      browserReady = true;
    } catch (_) {
      // Native-only development builds can still host phone clients.
    }
    addresses = [
      for (final net in await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      ))
        for (final ip in net.addresses) ip.address,
    ];
    if (closed) return;
    final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    if (closed) {
      await server.close();
      return;
    }
    _server = server;
    server.listen(_accept);
    try {
      final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      if (closed) {
        socket.close();
        return;
      }
      _beacon = socket;
      socket.broadcastEnabled = true;
      socket.listen((_) {}, onError: (_) {});
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_game == null && count < 4) {
          try {
            socket.send(
              utf8.encode('pocket-ludo-1'),
              InternetAddress('255.255.255.255'),
              port,
            );
          } on SocketException {
            /* Manual IP remains available. */
          }
        }
      });
    } on SocketException {
      /* Broadcast is optional. */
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
      final data = await rootBundle.load(
        'browser/${path.replaceAll("/", "__")}',
      );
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
      response.add(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } catch (_) {
      response.statusCode = 404;
    } finally {
      await response.close();
    }
  }

  Future<void> _accept(HttpRequest request) async {
    if (browserReady &&
        request.method == 'GET' &&
        !WebSocketTransformer.isUpgradeRequest(request)) {
      await _sendAsset(request);
      return;
    }
    final origin = request.headers['origin'];
    final local = request.requestedUri.host;
    if (request.uri.path != '/play/$code' ||
        !WebSocketTransformer.isUpgradeRequest(request) ||
        (origin != null &&
            (origin.length != 1 ||
                (local != '127.0.0.1' && !addresses.contains(local)) ||
                origin.first != 'http://$local:$port'))) {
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
    if (closed || _game != null || count >= 4) {
      await ws.close(1008, 'Room unavailable');
      return;
    }
    ws.pingInterval = const Duration(seconds: 8);
    _peers.add(ws);
    ws.listen(
      (raw) {
        final msg = decode(raw);
        if (msg['action'] is int && msg['version'] is int) {
          _apply(_peers.indexOf(ws) + 1, msg['version'], msg['action']);
        }
      },
      onError: (_) => _lost(ws),
      onDone: () => _lost(ws),
    );
    _publish();
  }

  void _lost(WebSocket ws) {
    if (closed || !_peers.remove(ws)) return;
    if (_game != null && _game!.winner >= 0) return;
    if (_game != null) {
      error = 'A player disconnected. Return to the menu to start again.';
    }
    _publish();
  }

  Future<void> join(String address, String pin) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) throw const FormatException();
    late final Stream<dynamic> incoming;
    if (kIsWeb) {
      final url = Uri(
        scheme: Uri.base.scheme == 'https' ? 'wss' : 'ws',
        host: Uri.base.host,
        port: port,
        path: '/play/$pin',
      );
      final channel = WebSocketChannel.connect(url);
      try {
        await channel.ready.timeout(const Duration(seconds: 7));
      } catch (_) {
        await channel.stream
            .drain<void>()
            .catchError((_) {})
            .timeout(const Duration(seconds: 1), onTimeout: () {});
        rethrow;
      }
      if (closed) {
        await channel.sink.close();
        return;
      }
      _browser = channel;
      incoming = channel.stream;
    } else {
      final ip = InternetAddress.tryParse(address);
      if (ip == null || ip.type != InternetAddressType.IPv4) {
        throw const FormatException();
      }
      final http = HttpClient()..connectionTimeout = const Duration(seconds: 5);
      try {
        final ws = await WebSocket.connect(
          'ws://$address:$port/play/$pin',
          customClient: http,
        ).timeout(const Duration(seconds: 7));
        if (closed) {
          await ws.close();
          return;
        }
        _client = ws;
        ws.pingInterval = const Duration(seconds: 8);
        incoming = ws;
      } finally {
        http.close();
      }
    }
    void disconnected() {
      if (closed || (state?['winner'] ?? -1) >= 0) return;
      error = 'Room full, closed or disconnected.';
      notifyListeners();
    }

    incoming.listen(
      (raw) {
        final msg = decode(raw);
        if (closed || msg['seat'] is! int || msg['count'] is! int) return;
        seat = msg['seat'];
        count = msg['count'];
        state = msg['game'];
        error = msg['error'];
        notifyListeners();
      },
      onDone: disconnected,
      onError: (_) => disconnected(),
    );
  }

  void start() {
    if (count < 2 || _server == null || _game != null) return;
    _timer?.cancel();
    _game = Game(count);
    _publish();
  }

  void play(int action) {
    if (state == null || error != null) return;
    final version = state!['version'] as int;
    if (_browser != null) {
      _browser!.sink.add(jsonEncode({'version': version, 'action': action}));
    } else if (_client == null) {
      final player = offline ? _game!.turn : 0;
      if (offline && bots[player]) return;
      _apply(player, version, action);
    } else {
      _client!.add(jsonEncode({'version': version, 'action': action}));
    }
  }

  void _apply(int s, int version, int action) {
    if (!closed && error == null && (_game?.act(s, version, action) ?? false)) {
      _publish();
    }
  }

  void _publish() {
    if (!offline) count = _peers.length + 1;
    final game = _game;
    state = game?.snapshot();
    for (var i = 0; i < _peers.length; i++) {
      _peers[i].add(
        jsonEncode({
          'seat': i + 1,
          'count': count,
          'game': state,
          'error': error,
        }),
      );
    }
    notifyListeners();
    // Only the local game or hotspot host schedules moves. Keep the roll
    // and the hop as separate revisions so guests animate both in order.
    if (game == null) return;
    _timer?.cancel();
    if (game.winner >= 0 || error != null) return;
    final forced = game.forcedMove;
    if (forced == null && !(offline && bots[game.turn])) return;
    final seat = game.turn, revision = game.version;
    final action = forced ?? game.bot();
    _timer = Timer(
      Duration(milliseconds: game.roll == 0 ? 1450 : 1050),
      () => _apply(seat, revision, action),
    );
  }

  @override
  void dispose() {
    closed = true;
    _timer?.cancel();
    _beacon?.close();
    _client?.close();
    _browser?.sink.close();
    for (final peer in _peers) {
      peer.close();
    }
    _server?.close(force: true);
    super.dispose();
  }
}
