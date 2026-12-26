import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/Crew.dart';

void main() {
  testWidgets('Today card shows the 2 minute button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TodayCard(onStart: () {}))),
    );

    expect(find.text('One small step today'), findsOneWidget);
    expect(find.text('Just 2 minutes'), findsOneWidget);
  });
}