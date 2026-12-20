import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'game.dart';
import 'lan.dart';
import 'online.dart';
export 'lan.dart' show Packet, port, Listing;
export 'online.dart' show online;

bool get pcHost =>
    kIsWeb &&
    (Uri.base.host == '127.0.0.1' || Uri.base.host == 'localhost') &&
    Uri.base.port == port;

class Room extends ChangeNotifier {
  Room({this.name = 'Nobbie', this.preferred});
  final String name;
  int? preferred;
  List<String> labels = [];
  List<int> seatColors = [];
  late final OnlineSession cloud = OnlineSession(_receive, (message) {
    if (!closed) {
      error = message;
      notifyListeners();
    }
  });
  Timer? _timer;
  LanServer? _server;
  Discovery? _discovery;
  WebSocketChannel? _scan;
  WebSocketChannel? _browser;
  WebSocket? _client;
  Game? _game;
  Packet? state;
  Map<String, Listing> nearby = {};
  int seat = 0, count = 1;
  bool solo = false, closed = false, locked = true;
  String? error;
  String code = '';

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
    final start = preferred ?? 0;
    seatColors = [
      for (int s = 0; s < count; s++) (start + colorOf(s, count)) % 4,
    ];
    labels = [
      for (int i = 0; i < count; i++)
        bots[i]
            ? 'Bot'
            : i == bots.indexOf(false)
            ? name
            : 'Player ${i + 1}',
    ];
    _game = Game(count, colors: seatColors);
    _publish();
  }

  Future<void> host() async {
    if (online) {
      await cloud.enter(null, name, preferred ?? 0, '');
      return;
    }
    if (kIsWeb) {
      if (!pcHost) throw StateError('Open the PC launcher on this computer');

      await _web(Uri.base.host, '/host');
      return;
    }
    if (closed) return;
    _server = LanServer(
      ownerName: name,
      ownerColor: preferred ?? 0,
      asset: (name) async {
        final data = await rootBundle.load(name);
        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      },
      onState: _receive,
    );
    await _server!.listen();
  }

  void scan() {
    stopScan();
    nearby = {};
    if (online) {
      cloud.scan(_list);
      return;
    }
    if (!kIsWeb) {
      final discovery = Discovery();
      _discovery = discovery;
      discovery.listen(() {
        if (closed || discovery != _discovery) return;
        nearby = discovery.rooms;
        notifyListeners();
      });
      return;
    }
    final channel = WebSocketChannel.connect(
      Uri(scheme: 'ws', host: Uri.base.host, port: port, path: '/scan'),
    );
    _scan = channel;
    channel.ready.catchError((_) {});
    channel.stream.listen((data) {
      if (closed || channel != _scan) return;
      _list(decode(data));
    }, onError: (_) {});
  }

  void _list(Packet data) {
    nearby = {};
    for (final entry in data.entries) {
      final info = Listing.parse(entry.value);
      if (info != null) {
        nearby[entry.key.isEmpty ? Uri.base.host : entry.key] = info;
      }
    }
    notifyListeners();
  }

  void stopScan() {
    _discovery?.close();
    _discovery = null;
    _scan?.sink.close();
    _scan = null;
  }

  void _receive(Packet msg) {
    if (closed || msg['seat'] is! int || msg['count'] is! int) return;
    seat = msg['seat'];
    count = msg['count'];
    state = msg['game'];
    error = msg['error'];
    locked = msg['locked'] ?? true;
    if (msg['code'] is String) code = msg['code'];
    labels = (msg['names'] as List? ?? []).map(playerName).toList();
    seatColors = List<int>.from(msg['colors'] ?? []);
    notifyListeners();
  }

  void _disconnected() {
    if (closed || (state?['winner'] ?? -1) >= 0) return;
    error = 'Room full, closed or disconnected.';
    notifyListeners();
  }

  void _listen(Stream<dynamic> stream) {
    stream.listen(
      (raw) => _receive(decode(raw)),
      onDone: _disconnected,
      onError: (_) => _disconnected(),
    );
  }

  Map<String, String> get _identity => {
    'name': name,
    if (preferred != null) 'color': '$preferred',
  };

  Future<void> _web(String host, String path) async {
    final channel = WebSocketChannel.connect(
      Uri(
        scheme: 'ws',
        host: host,
        port: port,
        path: path,
        queryParameters: _identity,
      ),
    );
    try {
      await channel.ready.timeout(const Duration(seconds: 7));
    } catch (_) {
      channel.stream.listen((_) {}, onError: (_) {});
      channel.sink.close();
      rethrow;
    }
    if (closed) {
      await channel.sink.close();
      return;
    }
    _browser = channel;
    _listen(channel.stream);
  }

  Future<void> join(String address, String pin) async {
    if (pin.isNotEmpty && !RegExp(r'^\d{6}$').hasMatch(pin)) {
      throw const FormatException();
    }
    if (online) {
      try {
        await cloud.enter(address, name, preferred ?? 0, pin);
      } catch (_) {
        cloud.scan(_list);
        rethrow;
      }
      return;
    }
    final path = '/play/${pin.isEmpty ? "open" : pin}';
    if (kIsWeb) {
      await _web(pcHost ? address : Uri.base.host, path);
    } else {
      final ip = InternetAddress.tryParse(address);
      if (ip == null || ip.type != InternetAddressType.IPv4) {
        throw const FormatException();
      }
      final http = HttpClient()..connectionTimeout = const Duration(seconds: 5);
      try {
        final ws = await WebSocket.connect(
          Uri(
            scheme: 'ws',
            host: address,
            port: port,
            path: path,
            queryParameters: _identity,
          ).toString(),
          customClient: http,
        ).timeout(const Duration(seconds: 7));
        if (closed) {
          await ws.close();
          return;
        }
        _client = ws;
        ws.pingInterval = const Duration(seconds: 8);
        _listen(ws);
      } finally {
        http.close();
      }
    }
    stopScan();
  }

  void setLocked(bool value) {
    if (online) {
      cloud.command('lock', {'locked': value});
      return;
    }
    _server?.setLocked(value);
    _browser?.sink.add(jsonEncode({'locked': value}));
  }

  void start() {
    if (online) {
      cloud.command('start');
      return;
    }
    _server?.start();
    _browser?.sink.add(jsonEncode({'start': true}));
  }

  void play(int action) {
    if (state == null || error != null) return;
    final version = state!['version'] as int;
    if (offline) {
      final player = _game!.turn;
      if (!bots[player]) _apply(player, version, action);
    } else if (online) {
      cloud.command('play', {'version': version, 'action': action});
    } else if (_server != null) {
      _server!.play(0, version, action);
    } else {
      final frame = jsonEncode({'version': version, 'action': action});
      _browser?.sink.add(frame);
      _client?.add(frame);
    }
  }

  void _apply(int s, int version, int action) {
    if (!closed && _game!.act(s, version, action)) _publish();
  }

  void _publish() {
    final game = _game!;
    state = game.snapshot();
    notifyListeners();
    _timer?.cancel();
    if (game.winner >= 0) return;
    final forced = game.forcedMove;
    if (forced == null && !bots[game.turn]) return;
    final player = game.turn, revision = game.version;
    final action = forced ?? game.bot();
    _timer = Timer(
      Duration(milliseconds: game.roll == 0 ? 1450 : 1050),
      () => _apply(player, revision, action),
    );
  }

  @override
  void dispose() {
    closed = true;
    if (online) cloud.dispose();
    stopScan();
    _timer?.cancel();
    _server?.close();
    _client?.close();
    _browser?.sink.close();
    super.dispose();
  }
}
