import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ludo/hotspot.dart';
import 'package:pocket_ludo/lan.dart';

void main() {
  test('Android QR join accepts only exact local Pocket Ludo links', () {
    expect(parseRoomQr('http://192.168.1.9:$port/#join=123456'), (
      address: '192.168.1.9',
      pin: '123456',
    ));
    expect(parseRoomQr('http://172.20.10.1:$port/#join=open'), (
      address: '172.20.10.1',
      pin: '',
    ));
    for (final input in [
      'https://192.168.1.9:$port/#join=open',
      'http://example.com:$port/#join=123456',
      'http://8.8.8.8:$port/#join=123456',
      'http://192.168.1.9:80/#join=123456',
      'http://guest@192.168.1.9:$port/#join=123456',
      'http://192.168.1.9:$port/other#join=open',
      'http://192.168.1.9:$port/#join=1234567',
      'http://192.168.1.9:$port/#join=open&url=other',
      'http://192.168.1.9:$port/?foo=bar#join=open',
      'http://192.168.1.9:$port/#join=',
      '123456',
    ]) {
      expect(parseRoomQr(input), isNull, reason: input);
    }
  });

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
  test('Autojoin accepts only local game invites on the launcher port', () {
    expect(inviteToken('join=123456', port), '123456');
    expect(inviteToken('join=open', port), 'open');
    expect(inviteToken('join=123456', 443), isNull);
    for (final value in [
      'join=',
      'join=12345',
      'join=1234567',
      'join=open/other',
      'pair=123456',
    ]) {
      expect(inviteToken(value, port), isNull);
    }
  });
}
