import 'package:flutter/material.dart';

void main() {
  runApp(const QuizzApp());
}

class Question {
  const Question(this.text, this.options, this.correctIndex);

  final String text;
  final List<String> options;
  final int correctIndex;
}

class QuizzApp extends StatelessWidget {
  const QuizzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quizz',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6558F5)),
      ),
      home: const QuizScreen(),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const questions = [
    Question(
      'What is my favourite color?',
      ['Red', 'Green', 'Blue', 'Black'],
      3,
    ),
    Question(
      'Which language is used to build Flutter apps?',
      ['Kotlin', 'Dart', 'Swift', 'Java'],
      1,
    ),
    Question('How much you love me?',
     ['1000', '100,000', '1,000,000', 'infinite'], 3),
    Question(
      'What is the capital of France?',
      ['Rome', 'Madrid', 'Berlin', 'Paris'],
      3,
    ),
  ];

  int currentIndex = 0;
  int? selectedIndex;
  int score = 0;
  bool finished = false;

  void selectAnswer(int index) {
    if (selectedIndex != null) return;
    setState(() {
      selectedIndex = index;
      if (index == questions[currentIndex].correctIndex) {
        score++;
      }
    });
  }

  void nextQuestion() {
    if (selectedIndex == null) return;
    setState(() {
      if (currentIndex == questions.length - 1) {
        finished = true;
      } else {
        currentIndex++;
        selectedIndex = null;
      }
    });
  }

  void restart() {
    setState(() {
      currentIndex = 0;
      selectedIndex = null;
      score = 0;
      finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: finished ? _buildResult() : _buildQuestion(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion() {
    final question = questions[currentIndex];
    final progress = (currentIndex + 1) / questions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question ${currentIndex + 1} of ${questions.length}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '$score correct',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF6558F5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: const Color(0xFFE1E3EC),
            color: const Color(0xFF6558F5),
          ),
        ),
        const SizedBox(height: 32),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  question.text,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 28),
                ...List.generate(question.options.length, (index) {
                  final isSelected = selectedIndex == index;
                  final isCorrect = index == question.correctIndex;
                  Color? background;
                  Color? border;
                  if (selectedIndex != null) {
                    if (isCorrect) {
                      background = const Color(0xFFE5F6EC);
                      border = const Color(0xFF34A853);
                    } else if (isSelected) {
                      background = const Color(0xFFFFECEC);
                      border = const Color(0xFFEA4335);
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton(
                      onPressed: () => selectAnswer(index),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        backgroundColor: background,
                        side: BorderSide(
                          color: border ?? const Color(0xFFD8DAE5),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        question.options[index],
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        FilledButton(
          onPressed: selectedIndex == null ? null : nextQuestion,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            currentIndex == questions.length - 1 ? 'See result' : 'Next',
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final percentage = (score / questions.length * 100).round();

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              size: 72,
              color: Color(0xFFFFB300),
            ),
            const SizedBox(height: 20),
            Text(
              'Quiz complete! Excellent My Baby 😘 (Omimty)',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$score out of ${questions.length} correct',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              '$percentage%',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: const Color(0xFF6558F5),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: restart,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Try again'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(220, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
