import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/main.dart';

void main() {
  testWidgets('Memora app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MemoraApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
