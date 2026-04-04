import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:openclaw_manager/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const OpenClawManagerApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
