import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nikowirra/main.dart';

void main() {
  testWidgets('App launches and shows the NikoWirra brand screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NikoWirraApp());

    expect(find.text('NikoWirra'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
