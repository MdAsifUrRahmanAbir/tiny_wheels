import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cycle_game/main.dart';

void main() {
  testWidgets('App boots to splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CycleBabyRunnerApp());
    await tester.pump();

    expect(find.text('CYCLE BABY RUNNER'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
