import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:number_generator/main.dart';

void main() {
  testWidgets('Game starts and a guess moves to the next round', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NumberGeneratorApp());

    // Initial state
    expect(find.text('Number Generator'), findsOneWidget);
    expect(find.text('Round 1 / 10'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);

    // Make a guess
    await tester.tap(find.text('Higher'));
    await tester.pump();

    // The hidden number is revealed and the Next button appears
    expect(find.text('?'), findsNothing);
    expect(find.text('Next Round'), findsOneWidget);

    // Go to round 2
    await tester.tap(find.text('Next Round'));
    await tester.pump();
    expect(find.text('Round 2 / 10'), findsOneWidget);
  });
}
