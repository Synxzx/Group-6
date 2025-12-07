import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ignore_for_file: deprecated_member_use

import '../models/question.dart';
import '../services/storage.dart';

class AddQuestionPage extends StatefulWidget {
  const AddQuestionPage({super.key});

  @override
  State<AddQuestionPage> createState() => _AddQuestionPageState();
}

class _AddQuestionPageState extends State<AddQuestionPage> {
  final _formKey = GlobalKey<FormState>();
  final _questionCtl = TextEditingController();
  final List<TextEditingController> _optionCtls = [TextEditingController(), TextEditingController()];
  int _answerIndex = 0;
  bool _isTrueFalse = false;
  Question? _existingQuestion;
  Timer? _autoSaveTimer;

  @override
  void initState() {
    super.initState();

    // Add listeners for auto-save
    _questionCtl.addListener(_scheduleAutoSave);
    for (var controller in _optionCtls) {
      controller.addListener(_scheduleAutoSave);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get the existing question from go_router's extra parameter
    // This is called after initState and before build, when context is available
    if (_existingQuestion == null) {
      _existingQuestion = GoRouterState.of(context).extra as Question?;
      if (_existingQuestion != null) {
        // Editing existing question - load its data
        _questionCtl.text = _existingQuestion!.text;
        for (var c in _optionCtls) {
          c.dispose();
        }
        _optionCtls.clear();
        for (var opt in _existingQuestion!.options) {
          _optionCtls.add(TextEditingController(text: opt));
        }
        _answerIndex = _existingQuestion!.answerIndex;
        if (_existingQuestion!.options.length == 2 &&
            _existingQuestion!.options[0].toLowerCase() == 'true' &&
            _existingQuestion!.options[1].toLowerCase() == 'false') {
          _isTrueFalse = true;
        }
      } else {
        // Creating new question - try to load draft
        _loadDraft();
      }
    }
  }

  Future<void> _loadDraft() async {
    final draft = await Storage.loadQuestionDraft();
    if (draft != null && mounted) {
      setState(() {
        _questionCtl.text = draft['question'] ?? '';
        _answerIndex = draft['answerIndex'] ?? 0;
        _isTrueFalse = draft['isTrueFalse'] ?? false;

        final options = draft['options'] as List<dynamic>?;
        if (options != null && options.isNotEmpty) {
          for (var c in _optionCtls) {
            c.dispose();
          }
          _optionCtls.clear();
          for (var opt in options) {
            _optionCtls.add(TextEditingController(text: opt.toString()));
          }
        }
      });

      // Show a snackbar to inform user about loaded draft
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Draft loaded - you can continue editing'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  void _scheduleAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(seconds: 2), _saveDraft);
  }

  Future<void> _saveDraft() async {
    if (!_hasUnsavedChanges()) return;

    final draft = {
      'question': _questionCtl.text.trim(),
      'options': _optionCtls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
      'answerIndex': _answerIndex,
      'isTrueFalse': _isTrueFalse,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    await Storage.saveQuestionDraft(draft);
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _questionCtl.dispose();
    for (var c in _optionCtls) {
      c.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    setState(() {
      _optionCtls.add(TextEditingController());
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final qText = _questionCtl.text.trim();
    final rawOptions = _optionCtls.map((c) => c.text.trim()).toList();

    // Filter out empty options and validate we have at least 2
    final options = rawOptions.where((s) => s.isNotEmpty).toList();
    if (options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least one option')),
      );
      return;
    }
    if (options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide at least 2 options')),
      );
      return;
    }

    // Check for duplicate options
    final uniqueOptions = options.toSet();
    if (uniqueOptions.length != options.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All options must be unique')),
      );
      return;
    }

    // Ensure the selected answer index is valid
    if (_answerIndex >= options.length) {
      _answerIndex = 0; // Reset to first option if current selection is out of bounds
    }

    final id = _existingQuestion?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final q = Question(
      id: id,
      text: qText,
      options: options,
      answerIndex: _answerIndex,
    );

    try {
      final customs = await Storage.loadCustomQuestions();
      if (_existingQuestion != null) {
        final idx = customs.indexWhere((e) => e.id == _existingQuestion!.id);
        if (idx != -1) {
          customs[idx] = q;
        } else {
          // If editing but question not found, add as new
          customs.add(q);
        }
      } else {
        customs.add(q);
      }
      await Storage.saveCustomQuestions(customs);

      // Clear the draft since the question was saved successfully
      await Storage.clearQuestionDraft();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question saved successfully!')),
      );
      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving question: $e')),
      );
    }
  }

  bool _hasUnsavedChanges() {
    final questionText = _questionCtl.text.trim();
    if (questionText.isNotEmpty) return true;

    final hasOptions = _optionCtls.any((controller) => controller.text.trim().isNotEmpty);
    if (hasOptions) return true;

    return false;
  }

  void _handleBackPressed(BuildContext context) {
    if (!_hasUnsavedChanges()) {
      context.go('/');
      return;
    }

    showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text('You have unsaved changes. Are you sure you want to leave?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Discard'),
          ),
        ],
      ),
    ).then((shouldLeave) {
      if (shouldLeave == true) {
        // Use a post-frame callback to ensure context is still valid
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.go('/');
          }
        });
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Add Question / Flashcard'),
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              _handleBackPressed(context);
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
              Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                // Question input
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: TextFormField(
                      controller: _questionCtl,
                      decoration: InputDecoration(
                        labelText: 'Question',
                        hintText: 'Enter your question here...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.question_mark),
                      ),
                      maxLines: 3,
                      validator: (v) {
                        final text = (v ?? '').trim();
                        if (text.isEmpty) return 'Please enter a question';
                        if (text.length < 5) return 'Question should be at least 5 characters long';
                        return null;
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Question type selector
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question Type',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          title: const Text('True / False Question'),
                          subtitle: const Text('Automatically creates True/False options'),
                          value: _isTrueFalse,
                          activeColor: Theme.of(context).colorScheme.primary,
                          onChanged: (v) {
                            setState(() {
                              _isTrueFalse = v;
                              if (v) {
                                // Dispose existing controllers
                                for (var c in _optionCtls) {
                                  c.dispose();
                                }
                                _optionCtls.clear();
                                // Add True/False options
                                _optionCtls.add(TextEditingController(text: 'True'));
                                _optionCtls.add(TextEditingController(text: 'False'));
                                _answerIndex = 0;
                              } else {
                                // Switching from True/False to custom options
                                if (_optionCtls.length < 2) {
                                  // Dispose existing controllers
                                  for (var c in _optionCtls) {
                                    c.dispose();
                                  }
                                  _optionCtls.clear();
                                  // Add empty controllers for custom options
                                  _optionCtls.add(TextEditingController());
                                  _optionCtls.add(TextEditingController());
                                }
                                _answerIndex = 0;
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Options section
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Answer Options',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (!_isTrueFalse)
                              TextButton.icon(
                                onPressed: _addOption,
                                icon: const Icon(Icons.add_circle),
                                label: const Text('Add Option'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Select the correct answer by tapping the radio button',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ...List.generate(_optionCtls.length, (i) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Card(
                              elevation: 1,
                              child: RadioListTile<int>(
                                title: TextFormField(
                                  controller: _optionCtls[i],
                                  decoration: InputDecoration(
                                    labelText: 'Option ${i + 1}',
                                    hintText: 'Enter option text...',
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                                  ),
                                  enabled: !_isTrueFalse,
                                  validator: (v) {
                                    final text = (v ?? '').trim();
                                    if (text.isEmpty) return 'Please enter option text';
                                    return null;
                                  },
                                ),
                                value: i,
                                groupValue: _answerIndex,
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      _answerIndex = v;
                                    });
                                  }
                                },
                                activeColor: Theme.of(context).colorScheme.primary,
                                secondary: !_isTrueFalse && _optionCtls.length > 2
                                    ? IconButton(
                                        icon: Icon(Icons.delete, color: Colors.red.shade400),
                                        onPressed: () => setState(() {
                                          _optionCtls.removeAt(i);
                                          if (_answerIndex >= _optionCtls.length) _answerIndex = _optionCtls.length - 1;
                                        }),
                                      )
                                    : null,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Save button
                ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Question', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
