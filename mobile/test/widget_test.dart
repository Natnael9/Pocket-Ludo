import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ludo/main.dart';

void main() {
  testWidgets('Small phone opens solo board and rolls', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PocketLudo());
    await tester.tap(find.text('Single player'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Roll dice'));
    await tester.pump();
    expect(find.textContaining('Red rolled'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
