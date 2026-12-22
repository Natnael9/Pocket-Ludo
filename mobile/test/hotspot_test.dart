import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ludo/hotspot.dart';
import 'package:pocket_ludo/lan.dart';
import 'package:pocket_ludo/peer_stub.dart';

class Link implements Peer {
  Link(this.event);
  final void Function(String) event;
  final frames = <Packet>[];
  bool closed = false;
  @override
  void send(String data) => frames.add(decode(data));
  @override
  void close() => closed = true;
}

void main() {
  test('Hotspot links target only the local game server', () {
    expect(guestUrl('192.168.1.9'), 'http://192.168.1.9:41862/');
    expect(guestUrl('http://172.20.10.1:41862/'), 'http://172.20.10.1:41862/');
    for (final value in [
      '10.00.0.1',
      '172.32.1.2',
      'localhost',
      '10.0.0.256',
      '10.0.1.1:80',
      '10.0.0.1@site.test',
    ]) {
      expect(guestUrl(value), isNull);
    }
  });
  test(
    'One invite per seat, unique colors, host controls rolls and cleanup',
    () {
      final links = <Link>[];
      late Packet state;
      final host = Hotspot(
        true,
        'Host',
        0,
        (p) => state = p,
        () {},
        connect: (_, callback) {
          final link = Link(callback);
          links.add(link);
          return link;
        },
      );
      addTearDown(host.close);
      host.invite();
      links.removeLast().event('cancel');
      for (int i = 0; i < 3; i++) {
        host.invite();
        host.invite();
        expect(links.length, i + 1);
        links.last.event(jsonEncode({'name': 'Guest $i', 'color': 0}));
      }
      host.invite();
      expect(links.length, 3);
      expect(state['colors'].toSet().length, 4);
      expect(links.last.frames.last['seat'], 3);
      links.last.event('close');
      expect(state['count'], 3);
      host.start();
      links.first.event('{"version":0,"action":-1,"seat":0}');
      expect(state['game']['version'], 0);
      host.play(0, -1);
      expect(state['game']['version'], 1);
      expect(links.first.frames.last['game'], state['game']);
      links.first.event('close');
      expect(state['disconnected'], true);
      expect(links[1].closed, true);
    },
  );
  test('Guest sends identity and actions to host', () {
    late Link link;
    late Packet received;
    final guest = Hotspot(
      false,
      'Guest',
      2,
      (p) => received = p,
      () {},
      connect: (_, event) => link = Link(event),
    );
    guest.invite();
    link.event('open');
    expect(link.frames.single, {'name': 'Guest', 'color': 2});
    link.event('{"seat":1,"count":2}');
    expect(received['seat'], 1);
    guest.play(1, -1);
    expect(link.frames.last, {'version': 1, 'action': -1});
    guest.close();
    expect(link.closed, true);
  });
}
