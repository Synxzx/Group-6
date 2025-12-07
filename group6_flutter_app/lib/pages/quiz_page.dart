import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ignore_for_file: deprecated_member_use

import '../models/question.dart';
import '../services/storage.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List<Question> _questions = [];
  int _index = 0;
  int _score = 0;
  int? _selected;
  Map<int, int> _answers = {}; // Store user's answers by question index
  bool _isResuming = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final customs = await Storage.loadCustomQuestions();
    final combined = [...sampleQuestions, ...customs];
    combined.shuffle();

    // Check if there's a saved quiz state to resume
    final savedState = await Storage.loadQuizState();
    if (savedState != null && savedState['questions'] != null) {
      // Try to match the saved questions with current questions
      final savedQuestions = savedState['questions'] as List<dynamic>;
      final savedAnswers = savedState['answers'] as Map<String, dynamic>? ?? {};

      // Check if we can resume (same number of questions and some answers exist)
      if (savedQuestions.length == combined.length && savedAnswers.isNotEmpty) {
        setState(() {
          _questions = combined;
          _index = savedState['currentIndex'] ?? 0;
          _score = savedState['score'] ?? 0;
          _answers = savedAnswers.map((key, value) => MapEntry(int.parse(key), value as int));
          _isResuming = true;
        });

        // Show resume message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Resumed your quiz from where you left off!'),
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }
    }

    // Start fresh quiz
    setState(() {
      _questions = combined;
      _index = 0;
      _score = 0;
      _answers = {};
      _isResuming = false;
    });
  }

  void _submit() {
    if (_selected == null) return;

    final q = _questions[_index];
    final isCorrect = _selected == q.answerIndex;

    // Store the answer
    _answers[_index] = _selected!;

    // Update score if correct
    if (isCorrect) _score++;

    setState(() {
      _index++;
      _selected = null;
    });

    // Save quiz state after each answer
    _saveQuizState();

    if (_index >= _questions.length) {
      _finish();
    }
  }

  Future<void> _saveQuizState() async {
    if (_questions.isEmpty) return;

    final quizState = {
      'currentIndex': _index,
      'score': _score,
      'answers': _answers,
      'questions': _questions.map((q) => q.toJson()).toList(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    await Storage.saveQuizState(quizState);
  }

  Future<void> _finish() async {
    final total = _questions.length;
    final high = await Storage.loadHighScore();
    if (_score > high) await Storage.saveHighScore(_score);

    // Clear the saved quiz state since quiz is finished
    await Storage.clearQuizState();

    if (!mounted) return;

    await showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Quiz finished'),
              content: Text('Score: $_score / $total'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                  },
                  child: const Text('OK'),
                ),
              ],
            ));

    if (!mounted) return;

    // Navigate back to home after dialog is closed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.go('/');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading questions...', style: TextStyle(fontSize: 16)),
            ],
          ),
        ),
      );
    }

    if (_index >= _questions.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(
          child: Text('Calculating results...', style: TextStyle(fontSize: 18)),
        ),
      );
    }

    final q = _questions[_index];

    // Set selected answer from saved answers if resuming
    if (_selected == null && _answers.containsKey(_index)) {
      _selected = _answers[_index];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isResuming ? 'Quiz (Resumed)' : 'Quiz'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Leave Quiz?'),
                content: const Text('Are you sure you want to leave the quiz? Your progress will be lost.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: const Text('Leave'),
                  ),
                ],
              ),
            ).then((shouldLeave) {
              if (shouldLeave == true) {
                // Save current state before leaving (in case they want to resume later)
                _saveQuizState();
                // Use a post-frame callback to ensure context is still valid
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    context.go('/');
                  }
                });
              }
            });
          },
          tooltip: 'Back to Home',
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.1),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator
              LinearProgressIndicator(
                value: (_index + 1) / _questions.length,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),

              // Question counter
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    'Question ${_index + 1} of ${_questions.length} (${_answers.length} answered)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Question text
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    q.text,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Options
              Expanded(
                child: ListView.builder(
                  itemCount: q.options.length,
                  itemBuilder: (context, i) {
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: RadioListTile<int>(
                        title: Text(
                          q.options[i],
                          style: const TextStyle(fontSize: 16),
                        ),
                        value: i,
                        groupValue: _selected,
                        onChanged: (v) {
                          if (v != null) {
                            setState(() {
                              _selected = v;
                            });
                          }
                        },
                        activeColor: Theme.of(context).colorScheme.primary,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    );
                  },
                ),
              ),

              // Submit button
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _selected == null ? null : _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: _selected == null
                      ? Colors.grey
                      : Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade400,
                ),
                child: Text(
                  'Submit Answer',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
