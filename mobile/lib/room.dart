import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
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

  Future<void> _accept(HttpRequest request) async {
    if (request.uri.path != '/play/$code' ||
        !WebSocketTransformer.isUpgradeRequest(request) ||
        request.headers['origin'] != null) {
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
    final ip = InternetAddress.tryParse(address);
    if (ip == null ||
        ip.type != InternetAddressType.IPv4 ||
        !RegExp(r'^\d{6}$').hasMatch(pin)) {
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
      void disconnected() {
        if (closed || (state?['winner'] ?? -1) >= 0) return;
        error = 'Room full, closed or disconnected.';
        notifyListeners();
      }

      ws.listen(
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
    } finally {
      http.close();
    }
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
    if (_client == null) {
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
    for (final peer in _peers) {
      peer.close();
    }
    _server?.close(force: true);
    super.dispose();
  }
}
