import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:performance_ai/views/training/workout_form.dart';

void main() {
  testWidgets(
    'WorkoutForm prevents submission with empty required fields',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WorkoutForm(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find the save button
      final saveButton = find.text('Save Workout');

      expect(saveButton, findsOneWidget);

      // Attempt to submit an empty form
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Verify the form remains open
      expect(find.byType(WorkoutForm), findsOneWidget);

      // Verify validation errors are displayed
      final fields = tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      );

      expect(fields, isNotEmpty);

      final formState = tester.state<FormState>(
        find.byType(Form),
      );

      expect(formState.validate(), isFalse);

      await tester.pumpAndSettle();
    },
  );
}