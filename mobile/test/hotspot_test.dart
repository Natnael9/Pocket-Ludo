import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ludo/hotspot.dart';
import 'package:pocket_ludo/lan.dart';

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
