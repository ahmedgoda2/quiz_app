import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

void main() => runApp(const QuizApp());

class Question {
  const Question(
    this.text,
    this.options,
    this.correctIndex,
    this.category,
    this.level,
    this.explanation,
  );
  final String text;
  final List<String> options;
  final int correctIndex;
  final String category;
  final String level;
  final String explanation;
}

/// The most questions one round can have.
const roundLength = 5;

const questionBank = <Question>[
  Question(
    'What is the largest planet in our solar system?',
    ['Earth', 'Saturn', 'Jupiter', 'Neptune'],
    2,
    'Science',
    'Easy',
    'Jupiter is the largest planet in our solar system.',
  ),
  Question(
    'Which planet is known as the Red Planet?',
    ['Venus', 'Mars', 'Mercury', 'Saturn'],
    1,
    'Science',
    'Easy',
    'Iron-rich dust gives Mars its reddish color.',
  ),
  Question(
    'Which gas do plants absorb from the atmosphere?',
    ['Oxygen', 'Nitrogen', 'Carbon dioxide', 'Hydrogen'],
    2,
    'Science',
    'Medium',
    'Plants use carbon dioxide during photosynthesis.',
  ),
  Question(
    'What is the chemical symbol for gold?',
    ['Ag', 'Au', 'Gd', 'Go'],
    1,
    'Science',
    'Hard',
    'Au comes from the Latin word aurum.',
  ),
  Question(
    'What is the capital of France?',
    ['Rome', 'Madrid', 'Berlin', 'Paris'],
    3,
    'Geography',
    'Easy',
    'Paris is the capital and largest city of France.',
  ),
  Question(
    'Which is the largest ocean on Earth?',
    ['Atlantic', 'Indian', 'Arctic', 'Pacific'],
    3,
    'Geography',
    'Easy',
    'The Pacific Ocean is the largest and deepest ocean.',
  ),
  Question(
    'What is the capital of Japan?',
    ['Seoul', 'Tokyo', 'Kyoto', 'Osaka'],
    1,
    'Geography',
    'Medium',
    'Tokyo is Japan’s capital city.',
  ),
  Question(
    'Which country has the most natural lakes?',
    ['Canada', 'Brazil', 'Russia', 'China'],
    0,
    'Geography',
    'Hard',
    'Canada has more lakes than any other country.',
  ),
  Question(
    'Which language is used to build Flutter apps?',
    ['Kotlin', 'Dart', 'Swift', 'Java'],
    1,
    'Technology',
    'Easy',
    'Flutter apps are written in Dart.',
  ),
  Question(
    'What does CPU stand for?',
    [
      'Central Processing Unit',
      'Computer Personal Unit',
      'Core Program Utility',
      'Central Power User',
    ],
    0,
    'Technology',
    'Easy',
    'CPU means Central Processing Unit.',
  ),
  Question(
    'Which data structure follows FIFO order?',
    ['Stack', 'Queue', 'Tree', 'Graph'],
    1,
    'Technology',
    'Medium',
    'A queue processes items First In, First Out.',
  ),
  Question(
    'What does HTTP status code 404 mean?',
    ['Success', 'Forbidden', 'Not Found', 'Server Error'],
    2,
    'Technology',
    'Hard',
    '404 indicates the requested resource was not found.',
  ),
  Question(
    'How many days are there in a week?',
    ['5', '6', '7', '8'],
    2,
    'General',
    'Easy',
    'A week has seven days.',
  ),
  Question(
    'How many sides does a hexagon have?',
    ['5', '6', '7', '8'],
    1,
    'General',
    'Easy',
    'The prefix “hex” means six.',
  ),
  Question(
    'Which instrument has keys, pedals, and strings?',
    ['Violin', 'Piano', 'Flute', 'Drum'],
    1,
    'General',
    'Medium',
    'A piano uses keys to strike strings.',
  ),
  Question(
    'How many rings are on the Olympic flag?',
    ['4', '5', '6', '7'],
    1,
    'General',
    'Hard',
    'The Olympic symbol has five interlocking rings.',
  ),
];

class QuizApp extends StatefulWidget {
  const QuizApp({super.key});
  @override
  State<QuizApp> createState() => _QuizAppState();
}

class _QuizAppState extends State<QuizApp> {
  bool arabic = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Quiz App',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6558F5)),
      scaffoldBackgroundColor: const Color(0xFFF5F6FA),
    ),
    home: QuizScreen(
      arabic: arabic,
      onLanguageChanged: (value) => setState(() => arabic = value),
    ),
  );
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.arabic,
    required this.onLanguageChanged,
  });
  final bool arabic;
  final ValueChanged<bool> onLanguageChanged;
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const purple = Color(0xFF6558F5);
  final prefsFuture = SharedPreferences.getInstance();
  final List<Question> customQuestions = [];
  List<Question> round = [];
  List<String> history = [];
  String category = 'All', level = 'Easy';
  int currentIndex = 0, score = 0, secondsLeft = 20, bestScore = 0;
  int? selectedIndex;
  bool playing = false, finished = false, sound = true, reduceMotion = false;
  Timer? timer;

  String tr(String en, String ar) => widget.arabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await prefsFuture;
    if (!mounted) return;
    setState(() {
      bestScore = prefs.getInt('bestScore') ?? 0;
      history = prefs.getStringList('quizHistory') ?? [];
      sound = prefs.getBool('sound') ?? true;
      reduceMotion = prefs.getBool('reduceMotion') ?? false;
      customQuestions.addAll(
        (prefs.getStringList('customQuestions') ?? [])
            .map((e) => _questionFromJson(e))
            .whereType<Question>(),
      );
    });
  }

  Question? _questionFromJson(String value) {
    try {
      final m = jsonDecode(value) as Map<String, dynamic>;
      return Question(
        m['q'] as String,
        List<String>.from(m['o'] as List),
        m['a'] as int,
        'Custom',
        'Easy',
        m['e'] as String,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveSettings() async {
    final p = await prefsFuture;
    await p.setBool('sound', sound);
    await p.setBool('reduceMotion', reduceMotion);
  }

  /// The questions that fit the chosen category and difficulty.
  List<Question> get _pool => [...questionBank, ...customQuestions]
      .where(
        (q) =>
            (category == 'All' || q.category == category) &&
            (category == 'Custom' || level == 'All levels' || q.level == level),
      )
      .toList();

  void _startQuiz() {
    final pool = _pool..shuffle();
    if (pool.isEmpty) return;
    setState(() {
      round = pool.take(roundLength).toList();
      currentIndex = 0;
      score = 0;
      selectedIndex = null;
      finished = false;
      playing = true;
      secondsLeft = 20;
    });
    _startTimer();
  }

  void _startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || selectedIndex != null) {
        t.cancel();
        return;
      }
      if (secondsLeft <= 1) {
        setState(() {
          secondsLeft = 0;
          selectedIndex = -1;
        });
        t.cancel();
      } else {
        setState(() => secondsLeft--);
      }
    });
  }

  void _answer(int index) {
    if (selectedIndex != null) return;
    timer?.cancel();
    setState(() {
      selectedIndex = index;
      if (index == round[currentIndex].correctIndex) score++;
    });
    if (sound) {
      SystemSound.play(
        index == round[currentIndex].correctIndex
            ? SystemSoundType.click
            : SystemSoundType.alert,
      );
    }
  }

  Future<void> _next() async {
    if (selectedIndex == null) return;
    if (currentIndex < round.length - 1) {
      setState(() {
        currentIndex++;
        selectedIndex = null;
        secondsLeft = 20;
      });
      _startTimer();
    } else {
      timer?.cancel();
      setState(() {
        finished = true;
        playing = false;
      });
      final p = await prefsFuture;
      bestScore = score > bestScore ? score : bestScore;
      history.insert(
        0,
        '${DateTime.now().toIso8601String()}|$score|${round.length}|$category',
      );
      if (history.length > 10) history = history.take(10).toList();
      await p.setInt('bestScore', bestScore);
      await p.setStringList('quizHistory', history);
      if (mounted) setState(() {});
    }
  }

  Future<void> _addQuestion() async {
    final q = TextEditingController();
    final a = TextEditingController();
    final b = TextEditingController();
    final c = TextEditingController();
    final d = TextEditingController();
    final why = TextEditingController();

    int correct = 0;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, refresh) {
            return AlertDialog(
              title: Text(tr('Add a question', 'أضف سؤالًا')),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: q,
                      decoration: InputDecoration(
                        labelText: tr('Question', 'السؤال'),
                      ),
                    ),

                    RadioGroup<int>(
                      groupValue: correct,
                      onChanged: (value) {
                        refresh(() => correct = value!);
                      },
                      child: Column(
                        children: [
                          for (final pair in [a, b, c, d].asMap().entries)
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: pair.value,
                                    decoration: InputDecoration(
                                      labelText:
                                          '${tr('Option', 'اختيار')} ${pair.key + 1}',
                                    ),
                                  ),
                                ),
                                Radio<int>(value: pair.key),
                              ],
                            ),
                        ],
                      ),
                    ),

                    TextField(
                      controller: why,
                      decoration: InputDecoration(
                        labelText: tr('Explanation', 'الشرح'),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(tr('Cancel', 'إلغاء')),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(tr('Save', 'حفظ')),
                ),
              ],
            );
          },
        );
      },
    );

    final complete = [q, a, b, c, d].every((x) => x.text.trim().isNotEmpty);
    if (saved == true && !complete && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Not saved. Fill in the question and all four options.',
              'لم يُحفظ السؤال. اكتب السؤال والاختيارات الأربعة.',
            ),
          ),
        ),
      );
    }

    if (saved == true && complete) {
      final item = Question(
        q.text.trim(),
        [a.text.trim(), b.text.trim(), c.text.trim(), d.text.trim()],
        correct,
        'Custom',
        'Easy',
        why.text.trim(),
      );

      customQuestions.add(item);

      final p = await prefsFuture;

      await p.setStringList(
        'customQuestions',
        customQuestions.map((x) {
          return jsonEncode({
            'q': x.text,
            'o': x.options,
            'a': x.correctIndex,
            'e': x.explanation,
          });
        }).toList(),
      );

      if (mounted) {
        setState(() => category = 'Custom');
      }
    }

    q.dispose();
    a.dispose();
    b.dispose();
    c.dispose();
    d.dispose();
    why.dispose();
  }

  Future<void> _share() async {
    final text = tr(
      'I scored $score/${round.length} in Quiz App! Can you beat me?',
      'حققت $score من ${round.length} في كويز! تقدر تتفوق عليّ؟',
    );
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.arabic ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                child: playing
                    ? _quizView()
                    : finished
                    ? _resultView()
                    : _homeView(),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  String _startLabel(int count) {
    if (count == 0) {
      return tr('No questions here yet', 'لا توجد أسئلة هنا بعد');
    }
    return tr('Start quiz ($count)', 'ابدأ الاختبار ($count)');
  }

  Widget _homeView() {
    final available = _pool.length;
    final count = available < roundLength ? available : roundLength;
    return ListView(
      key: const ValueKey('home'),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Quiz App',
              style: Theme.of(context).textTheme.headlineLarge
                  ?.copyWith(fontWeight: FontWeight.bold, color: purple),
            ),
            TextButton.icon(
              onPressed: () => widget.onLanguageChanged(!widget.arabic),
              icon: const Icon(Icons.language),
              label: Text(widget.arabic ? 'English' : 'العربية'),
            ),
          ],
        ),
        Text(
          tr('Pick a topic and start playing', 'اختر فئة وابدأ اللعب'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.emoji_events, color: Colors.amber),
            title: Text(tr('Personal best', 'أفضل نتيجة')),
            trailing: Text(
              '$bestScore',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          tr('Category', 'الفئة'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Wrap(
          spacing: 8,
          children:
              ['All', 'Science', 'Geography', 'Technology', 'General', 'Custom']
                  .map(
                    (c) => ChoiceChip(
                      label: Text(_categoryName(c)),
                      selected: category == c,
                      onSelected: (_) => setState(() => category = c),
                    ),
                  )
                  .toList(),
        ),
        const SizedBox(height: 14),
        Text(
          tr('Difficulty', 'الصعوبة'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Wrap(
          spacing: 8,
          children: ['Easy', 'Medium', 'Hard', 'All levels']
              .map(
                (l) => ChoiceChip(
                  label: Text(_levelName(l)),
                  selected: level == l,
                  onSelected: (_) => setState(() => level = l),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: count == 0 ? null : _startQuiz,
          icon: const Icon(Icons.play_arrow),
          label: Text(_startLabel(count)),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        ),
        OutlinedButton.icon(
          onPressed: _addQuestion,
          icon: const Icon(Icons.add),
          label: Text(tr('Add custom question', 'أضف سؤالًا خاصًا')),
        ),
        const SizedBox(height: 8),
        Text(
          tr('Settings', 'الإعدادات'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SwitchListTile(
          title: Text(tr('Sound effects', 'المؤثرات الصوتية')),
          value: sound,
          onChanged: (v) {
            setState(() => sound = v);
            _saveSettings();
          },
        ),
        SwitchListTile(
          title: Text(tr('Reduce animations', 'تقليل الحركة')),
          value: reduceMotion,
          onChanged: (v) {
            setState(() => reduceMotion = v);
            _saveSettings();
          },
        ),
        if (history.isNotEmpty) ...[
          Text(
            tr('Recent results', 'النتائج الأخيرة'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          ...history.take(5).map((h) {
            final p = h.split('|');
            return ListTile(
              dense: true,
              leading: const Icon(Icons.history),
              title: Text('${p[1]}/${p[2]} · ${_categoryName(p[3])}'),
              subtitle: Text(p[0].substring(0, 10)),
            );
          }),
        ],
      ],
    );
  }

  String _categoryName(String value) => widget.arabic
      ? ({
              'All': 'الكل',
              'Science': 'علوم',
              'Geography': 'جغرافيا',
              'Technology': 'تقنية',
              'General': 'عام',
              'Custom': 'مخصص',
            }[value] ??
            value)
      : value;
  String _levelName(String value) => widget.arabic
      ? ({
              'Easy': 'سهل',
              'Medium': 'متوسط',
              'Hard': 'صعب',
              'All levels': 'كل المستويات',
            }[value] ??
            value)
      : value;

  Widget _quizView() {
    final q = round[currentIndex];
    final timedOut = selectedIndex == -1;
    return Column(
      key: const ValueKey('quiz'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${tr('Question', 'السؤال')} ${currentIndex + 1}/${round.length}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Chip(
              avatar: const Icon(Icons.timer_outlined, size: 18),
              label: Text('$secondsLeft s'),
              backgroundColor: secondsLeft <= 5 ? Colors.red.shade50 : null,
            ),
          ],
        ),
        LinearProgressIndicator(
          value: (currentIndex + 1) / round.length,
          minHeight: 7,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 28),
        Text(
          q.text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView(
            children: List.generate(q.options.length, (i) {
              final correct = i == q.correctIndex;
              final picked = i == selectedIndex;
              final answered = selectedIndex != null;
              final color = answered && correct
                  ? Colors.green
                  : answered && picked
                  ? Colors.red
                  : Colors.grey.shade300;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  onPressed: answered ? null : () => _answer(i),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: answered && correct
                        ? Colors.green.withAlpha(20)
                        : answered && picked
                        ? Colors.red.withAlpha(20)
                        : null,
                    side: BorderSide(
                      color: color,
                      width: answered && (correct || picked) ? 2 : 1,
                    ),
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(q.options[i])),
                      if (answered && correct)
                        const Icon(Icons.check_circle, color: Colors.green),
                      if (answered && picked && !correct)
                        const Icon(Icons.cancel, color: Colors.red),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
        if (selectedIndex != null)
          Card(
            color: const Color(0xFFEDEBFF),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                timedOut
                    ? tr('Time is up! ', 'انتهى الوقت! ') + q.explanation
                    : q.explanation,
              ),
            ),
          ),
        FilledButton(
          onPressed: selectedIndex == null ? null : _next,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: Text(
            currentIndex == round.length - 1
                ? tr('See result', 'عرض النتيجة')
                : tr('Next question', 'السؤال التالي'),
          ),
        ),
      ],
    );
  }

  Widget _resultView() => Center(
    key: const ValueKey('result'),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              size: 68,
              color: Colors.amber,
            ),
            const SizedBox(height: 16),
            Text(
              tr('Quiz complete!', 'انتهى الاختبار!'),
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              '$score / ${round.length}',
              style: Theme.of(context).textTheme.displayMedium
                  ?.copyWith(color: purple, fontWeight: FontWeight.bold),
            ),
            Text(tr('Best score: $bestScore', 'أفضل نتيجة: $bestScore')),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.share),
              label: Text(tr('Share result', 'مشاركة النتيجة')),
            ),
            TextButton.icon(
              onPressed: () => setState(() {
                finished = false;
              }),
              icon: const Icon(Icons.home),
              label: Text(tr('Back to topics', 'العودة للفئات')),
            ),
          ],
        ),
      ),
    ),
  );
}
