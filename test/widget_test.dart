import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_app/widgets/score_gauge.dart';

void main() {
  testWidgets('ScoreGauge renders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ScoreGauge())),
    );
    expect(find.text('657'), findsOneWidget);
  });
}
