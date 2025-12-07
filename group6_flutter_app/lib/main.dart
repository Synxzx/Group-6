// Organized files

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'pages/home_page.dart';
import 'pages/quiz_page.dart';
import 'pages/flashcards_page.dart';
import 'pages/add_question_page.dart';
import 'pages/manage_questions_page.dart';

void main() {
  runApp(const QuizFlashApp());
}

class QuizFlashApp extends StatelessWidget {
  const QuizFlashApp({super.key});

  @override
  Widget build(BuildContext context) {
    //go_router for better navigation
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) {
            return const HomePage();
          },
        ),
        GoRoute(
          path: '/quiz',
          builder: (BuildContext context, GoRouterState state) {
            return const QuizPage();
          },
        ),
        GoRoute(
          path: '/flashcards',
          builder: (BuildContext context, GoRouterState state) {
            return const FlashcardsPage();
          },
        ),
        GoRoute(
          path: '/add',
          builder: (BuildContext context, GoRouterState state) {
            return const AddQuestionPage();
          },
        ),
        GoRoute(
          path: '/manage',
          builder: (BuildContext context, GoRouterState state) {
            return const ManageQuestionsPage();
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'QuizArena',
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.green,
        // Enhanced theme for better visual appeal
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        cardTheme: const CardThemeData(
          elevation: 4,
          margin: EdgeInsets.all(8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      routerConfig: router,
    );
  }
}



