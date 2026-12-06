import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:performance_ai/viewmodels/training_viewmodel.dart';
import 'package:performance_ai/views/training/training_view.dart';
import 'package:performance_ai/views/training/workout_form.dart';

void main() {
  testWidgets(
    'TrainingView displays empty state and opens workout form',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => TrainingViewModel(),
          child: const MaterialApp(
            home: Scaffold(
              body: TrainingView(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify the Training screen is displayed
      expect(find.text('Training'), findsOneWidget);

      // Scroll to the empty workout state
      await tester.scrollUntilVisible(
        find.text('No workouts logged yet'),
        100,
      );

      expect(
        find.text('No workouts logged yet'),
        findsOneWidget,
      );

      // Find the manual workout logging button
      final addButton = find.byTooltip('Log Workout');

      expect(addButton, findsOneWidget);

      // Simulate tapping the button
      await tester.ensureVisible(addButton);
      await tester.tap(addButton);

      // Wait for the modal animation to finish
      await tester.pumpAndSettle();

      // Verify the workout form opened
      expect(find.byType(WorkoutForm), findsOneWidget);
    },
  );
}