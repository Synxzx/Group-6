class Question {
  final String id;
  final String text;
  final List<String> options;
  final int answerIndex;

  Question({
    required this.id,
    required this.text,
    required this.options,
    required this.answerIndex,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'options': options,
        'answerIndex': answerIndex,
      };

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: j['id'] as String,
        text: j['text'] as String,
        options: List<String>.from(j['options'] as List<dynamic>),
        answerIndex: j['answerIndex'] as int,
      );
}

// A few sample questions to bootstrap the app
List<Question> sampleQuestions = [
  Question(
    id: 's1',
    text: 'Which technique helps with long-term memory retention?',
    options: ['Rereading', 'Spaced repetition', 'Highlighting', 'Skipping'],
    answerIndex: 1,
  ),
  Question(
    id: 's2',
    text: 'True or False: Active recall is an effective study method.',
    options: ['True', 'False'],
    answerIndex: 0,
  ),
  Question(
    id: 's3',
    text: 'Which of these is a metacognitive strategy?',
    options: ['Summarization', 'Self-testing', 'Passive reading', 'Memorizing'],
    answerIndex: 1,
  ),
  Question(
    id: 's4',
    text: 'True or False: Multitasking improves learning efficiency.',
    options: ['True', 'False'],
    answerIndex: 1,
  ),
  Question(
    id: 's5',
    text: 'Which environment is best for focused study?',
    options: ['Noisy cafe always', 'A quiet, organized place', 'In bed', 'During social events'],
    answerIndex: 1,
  ),
];
