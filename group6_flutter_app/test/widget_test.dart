// Basic Flutter widget tests for QuizArena.
//
// These tests verify that our app's main components load correctly.

import 'package:flutter_test/flutter_test.dart';

import 'package:quizarena/main.dart';

void main() {
  testWidgets('App loads and shows home page', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const QuizFlashApp());

    // Wait for any async operations to complete
    await tester.pumpAndSettle();

    // Verify that the app title is shown
    expect(find.text('QuizArena'), findsOneWidget);

    // Verify that main navigation buttons are present
    expect(find.text('Start Quiz'), findsOneWidget);
    expect(find.text('Flashcards'), findsOneWidget);
    expect(find.text('Add Question / Flashcard'), findsOneWidget);
    expect(find.text('Manage Questions'), findsOneWidget);
  });

  testWidgets('High score displays correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const QuizFlashApp());

    // Wait for any async operations to complete
    await tester.pumpAndSettle();

    // Verify that high score is displayed (starts at 0)
    expect(find.textContaining('High score:'), findsOneWidget);
  });
}
