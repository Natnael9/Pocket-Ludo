import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'lan.dart';

bool get online => kIsWeb && Uri.base.port != port;

// Public deployments use a same-origin endpoint. No database credentials
// or local network addresses are exposed to browser code.
class OnlineSession {
  OnlineSession(this.update, this.failure);
  final void Function(Packet) update;
  final void Function(String) failure;
  String? id, token;
  int version = -1, revision = -1;
  Timer? _poll;
  bool closed = false, _reading = false;
  int _errors = 0;

  Future<Packet> _request(String op, [Packet? data]) async {
    final response = await http
        .post(
          Uri.base.resolve('/api/rooms'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'op': op,
            'id': id,
            'token': token,
            'since': version,
            ...?data,
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw StateError('Room unavailable');
    return jsonDecode(response.body) as Packet;
  }

  void _apply(Packet state) {
    if (closed || state['revision'] <= revision) return;
    revision = state['revision'];
    final frames = state['frames'] as List;
    if (frames.isEmpty && version < 0) update({...state, 'game': null});
    for (final frame in frames) {
      if (frame['version'] <= version) continue;
      version = frame['version'];
      update({...state, 'game': frame});
    }
  }

  Future<void> _wait() async {
    if (_reading || closed) return;
    _reading = true;
    try {
      _apply(await _request('poll'));
      _errors = 0;
    } catch (_) {
      if (++_errors >= 3 && !closed) {
        _poll?.cancel();
        failure('The game has ended or the connection was lost.');
      }
    } finally {
      _reading = false;
    }
  }

  Future<void> enter(String? roomId, String name, int color, String pin) async {
    _poll?.cancel();
    final state = await _request(roomId == null ? 'host' : 'join', {
      'id': roomId,
      'name': name,
      'color': color,
      'pin': pin,
    });
    id = state['id'];
    token = state['token'];
    if (closed) {
      unawaited(_leave());
      return;
    }
    _apply(state);
    _poll = Timer.periodic(const Duration(milliseconds: 1250), (_) => _wait());
  }

  void scan(void Function(Packet) show) {
    Future<void> read() async {
      if (_reading || closed) return;
      _reading = true;
      try {
        final list = await _request('list');
        if (!closed && id == null) show(list);
      } catch (_) {
        if (!closed && id == null) {
          failure('Online games are unavailable. Try again later.');
        }
      } finally {
        _reading = false;
      }
    }

    unawaited(read());
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => read());
  }

  Future<void> command(String op, [Packet? args]) async {
    if (closed || id == null) return;
    try {
      _apply(await _request(op, args));
    } catch (_) {
      if (!closed) unawaited(_wait());
    }
  }

  Future<void> _leave() async {
    try {
      await _request('leave');
    } catch (_) {
      /* Abandoned games expire. */
    }
  }

  void dispose() {
    _poll?.cancel();
    closed = true;
    if (id != null) unawaited(_leave());
  }
}
