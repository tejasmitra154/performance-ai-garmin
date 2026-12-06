import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:performance_ai/viewmodels/home_viewmodel.dart';
import 'package:performance_ai/views/home/home_view.dart';

void main() {
  testWidgets(
    'HomeView displays Garmin connection prompt when disconnected',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(),
          child: const MaterialApp(
            home: Scaffold(
              body: HomeView(),
            ),
          ),
        ),
      );

      expect(
        find.text('Connect Garmin'),
        findsOneWidget,
      );

      expect(
        find.text(
          'Connect your Garmin account in Profile to view your fitness metrics.',
        ),
        findsOneWidget,
      );
    },
  );
}