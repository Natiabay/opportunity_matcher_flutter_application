import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:scholarpath/main.dart';

void main() {
  testWidgets('ScholarPath app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ScholarPathApp()),
    );
    expect(find.text('ScholarPath'), findsWidgets);
  });
}
