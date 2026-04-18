import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/app.dart';

void main() {
  testWidgets('SmartifyApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartifyApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
