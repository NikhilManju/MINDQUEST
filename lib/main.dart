
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MindQuestApp());
}

class MindQuestApp extends StatelessWidget {
  const MindQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MINDQUEST',
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        scrollbars: false,
      ),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1020),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B7CFF),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class Puzzle {
  final String category;
  final String question;
  final List<String> options;
  final String answer;
  final String explanation;
  final IconData icon;
  final Color color;

  const Puzzle({
    required this.category,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
    required this.icon,
    required this.color,
  });
}

class PuzzleGenerator {
  static final Random random = Random();

  static int randomInt(int min, int max) =>
      min + random.nextInt(max - min + 1);

  static List<String> numericOptions(int answer, int spread) {
    final values = <int>{answer};

    while (values.length < 4) {
      final offset = randomInt(1, spread);
      final candidate = answer + (random.nextBool() ? offset : -offset);
      if (candidate >= 0) values.add(candidate);
    }

    final result = values.map((value) => value.toString()).toList();
    result.shuffle(random);
    return result;
  }

  static int _levelFor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return 1;
      case 'Medium':
        return 2;
      default:
        return 3;
    }
  }

  /// Creates a round with categories distributed as evenly as possible.
  /// Questions are also checked so the same wording does not appear twice.
  static List<Puzzle> generateRound(String difficulty, int count) {
    final level = _levelFor(difficulty);
    const categories = ['logic', 'math', 'science', 'language'];
    final categoryOrder = <String>[];

    while (categoryOrder.length < count) {
      final cycle = [...categories]..shuffle(random);
      categoryOrder.addAll(cycle);
    }

    final usedQuestions = <String>{};
    final puzzles = <Puzzle>[];

    for (final category in categoryOrder.take(count)) {
      Puzzle puzzle;
      var attempts = 0;
      do {
        puzzle = _generateCategory(category, level);
        attempts++;
      } while (usedQuestions.contains(puzzle.question) && attempts < 30);

      usedQuestions.add(puzzle.question);
      puzzles.add(puzzle);
    }

    return puzzles;
  }

  /// Kept for convenience when a single puzzle is needed.
  static Puzzle generate(String difficulty) {
    final categories = ['logic', 'math', 'science', 'language'];
    return _generateCategory(
      categories[random.nextInt(categories.length)],
      _levelFor(difficulty),
    );
  }

  static Puzzle _generateCategory(String category, int level) {
    switch (category) {
      case 'logic':
        return logicPuzzle(level);
      case 'math':
        return mathPuzzle(level);
      case 'science':
        return sciencePuzzle(level);
      default:
        return languagePuzzle(level);
    }
  }

  static Puzzle logicPuzzle(int level) {
    final patternType = random.nextInt(level == 1 ? 2 : 4);
    late final List<int> sequence;
    late final int answer;
    late final String explanation;

    if (patternType == 0) {
      final start = randomInt(2, 18);
      final step = randomInt(2, 5 + level * 3);
      sequence = List.generate(4, (index) => start + index * step);
      answer = sequence.last + step;
      explanation = 'The pattern adds $step each time. '
          '${sequence.last} + $step = $answer.';
    } else if (patternType == 1) {
      final start = randomInt(1, 5);
      sequence = List.generate(4, (index) => start * (index + 1) * 2);
      answer = sequence.last + start * 2;
      explanation = 'The numbers are multiples of ${start * 2}. '
          'The next number is $answer.';
    } else if (patternType == 2) {
      final start = randomInt(1, 5);
      sequence = List.generate(4, (index) => (start + index) * (start + index));
      final next = start + 4;
      answer = next * next;
      explanation = 'These are consecutive square numbers. '
          '$next × $next = $answer.';
    } else {
      final first = randomInt(1, 5);
      final second = randomInt(2, 8);
      sequence = [first, second, first + second, first + 2 * second];
      answer = sequence[2] + sequence[3];
      explanation = 'Each number is the sum of the previous two. '
          '${sequence[2]} + ${sequence[3]} = $answer.';
    }

    return Puzzle(
      category: 'CRITICAL THINKING',
      question: 'Find the missing number in this pattern:\n\n'
          '${sequence.join('   →   ')}   →   ?',
      options: numericOptions(answer, 15 + level * 8),
      answer: answer.toString(),
      explanation: explanation,
      icon: Icons.psychology,
      color: const Color(0xFF9B8AFF),
    );
  }

  static Puzzle mathPuzzle(int level) {
    late final String question;
    late final int answer;
    late final String explanation;

    if (level == 1) {
      final a = randomInt(12, 45);
      final b = randomInt(3, 20);
      if (random.nextBool()) {
        answer = a + b;
        question = 'A library has $a books and receives $b more. '
            'How many books does it have now?';
        explanation = '$a + $b = $answer. Add the new books to the original total.';
      } else {
        final larger = a + b;
        answer = larger - b;
        question = 'A box contained $larger pencils. $b pencils were given away. '
            'How many pencils remain?';
        explanation = '$larger − $b = $answer. Subtract the pencils given away.';
      }
    } else if (level == 2) {
      final a = randomInt(4, 12);
      final b = randomInt(3, 9);
      if (random.nextBool()) {
        answer = a * b;
        question = 'There are $a boxes with $b pencils in each. '
            'How many pencils are there altogether?';
        explanation = '$a × $b = $answer. Multiply the number of boxes by pencils per box.';
      } else {
        final total = a * b;
        answer = a;
        question = '$total stickers are shared equally among $b students. '
            'How many stickers does each student receive?';
        explanation = '$total ÷ $b = $answer. Divide the stickers equally.';
      }
    } else {
      final shelves = randomInt(4, 12);
      final items = randomInt(5, 12);
      final added = randomInt(4, 15);
      final sold = randomInt(2, 10);
      answer = shelves * items + added - sold;
      question = 'A shop has $shelves shelves with $items items on each. '
          'It receives $added more items and sells $sold. How many items remain?';
      explanation = 'First multiply: $shelves × $items = ${shelves * items}. '
          'Then add $added and subtract $sold: $answer.';
    }

    return Puzzle(
      category: 'MATHEMATICAL REASONING',
      question: question,
      options: numericOptions(answer, 20 + level * 12),
      answer: answer.toString(),
      explanation: explanation,
      icon: Icons.calculate,
      color: const Color(0xFF50D6C2),
    );
  }

  static Puzzle sciencePuzzle(int level) {
    final scenarios = [
      (
        'A student changes the amount of sunlight given to two plants '
            'while keeping water and soil the same. What is the student testing?',
        'Sunlight exposure',
        ['Amount of water', 'Type of soil', 'Size of the pot'],
        'Sunlight exposure is the independent variable because it is the '
            'factor deliberately changed.'
      ),
      (
        'A student investigates whether warmer water dissolves sugar faster. '
            'Which factor is deliberately changed?',
        'Water temperature',
        ['Amount of sugar', 'Shape of the glass', 'Stirring time'],
        'Water temperature is the independent variable: it is changed to '
            'observe its effect on dissolving time.'
      ),
      (
        'A student tests which paper towel absorbs the most water. '
            'What should be measured?',
        'Amount of water absorbed',
        ['Colour of the towel', 'Brand name', 'Size of the container'],
        'The amount of water absorbed is the dependent variable because '
            'it is the result being measured.'
      ),
      (
        'A student compares plant growth using different types of soil. '
            'Which condition should be kept the same for a fair test?',
        'Amount of sunlight',
        ['Type of soil', 'Plant growth result', 'Soil brand being tested'],
        'Sunlight should be controlled so that soil type is the main '
            'difference between the plants.'
      ),
    ];

    final scenario = scenarios[random.nextInt(scenarios.length)];
    final options = [scenario.$2, ...scenario.$3]..shuffle(random);

    return Puzzle(
      category: 'SCIENTIFIC REASONING',
      question: scenario.$1,
      options: options,
      answer: scenario.$2,
      explanation: scenario.$4,
      icon: Icons.science,
      color: const Color(0xFFFFB65C),
    );
  }

  static Puzzle languagePuzzle(int level) {
    const words = [
      'PLANET', 'GARDEN', 'BRIDGE', 'STREAM', 'PUZZLE', 'NATURE',
      'REASON', 'SILVER', 'MARKET', 'POCKET', 'FRIEND', 'ENERGY',
      'CASTLE', 'BOTTLE', 'ORANGE', 'SCHOOL', 'TRAVEL', 'WINTER',
      'FLOWER', 'JUNGLE',
    ];

    final word = words[random.nextInt(words.length)];
    final letters = word.split('');
    do {
      letters.shuffle(random);
    } while (letters.join() == word);
    final scrambled = letters.join();

    final distractors = words.where((candidate) => candidate != word).toList()
      ..shuffle(random);
    final options = [word, ...distractors.take(3)]..shuffle(random);

    final hint = level == 1
        ? 'Hint: Think of a familiar word.'
        : level == 2
            ? 'Hint: Look for a meaningful word.'
            : 'Hint: Rearrange every letter carefully.';

    return Puzzle(
      category: 'LANGUAGE SKILLS',
      question: 'Unscramble the letters below to discover the hidden word:\n\n'
          '$scrambled\n\n$hint',
      options: options,
      answer: word,
      explanation: 'The correct arrangement of $scrambled is $word.',
      icon: Icons.menu_book,
      color: const Color(0xFFFF7F9E),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String difficulty = 'Easy';

  void startGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(difficulty: difficulty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: Column(
                children: [
                  const SizedBox(height: 35),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B7CFF).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 58,
                      color: Color(0xFFAC9FFF),
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'MINDQUEST',
                    style: TextStyle(
                      fontSize: 39,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'THE MYSTERY CHALLENGE',
                    style: TextStyle(
                      color: Color(0xFFAC9FFF),
                      letterSpacing: 3,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Think smarter. Solve mysteries. '
                    'Challenge your mind.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 38),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'CHOOSE YOUR CHALLENGE',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                        color: Colors.white60,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...[
                    ('Easy', '5 questions • Beginner'),
                    ('Medium', '7 questions • Intermediate'),
                    ('Hard', '10 questions • Advanced'),
                  ].map((item) {
                    final selected = difficulty == item.$1;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () =>
                            setState(() => difficulty = item.$1),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF8B7CFF)
                                    .withValues(alpha: 0.2)
                                : const Color(0xFF171E32),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFF9B8AFF)
                                  : Colors.white12,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color: const Color(0xFFAC9FFF),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.$1,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.$2,
                                      style: const TextStyle(
                                        color: Colors.white60,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: FilledButton(
                      onPressed: startGame,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF8B7CFF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'START CHALLENGE  →',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'FOUR SKILLS. ONE CHALLENGE. ENDLESS POSSIBILITIES.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 9,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 35),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 18),
                  const Text(
                    'DEVELOPED BY',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'M. Nikhil Manju Acharya',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: () async {
                          final url = Uri.parse('https://github.com/NikhilManju');
                          await launchUrl(url);
                        },
                        icon: const Icon(Icons.code, size: 17),
                        label: const Text('GitHub'),
                      ),
                      const SizedBox(width: 12),
                      TextButton.icon(
                        onPressed: () async {
                          final url = Uri.parse(
                            'https://www.linkedin.com/in/nikhil-manju-acharya-35043737a/',
                          );
                          await launchUrl(url);
                        },
                        icon: const Icon(Icons.work_outline, size: 17),
                        label: const Text('LinkedIn'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '© MINDQUEST',
                    style: TextStyle(
                      color: Colors.white30,
                      fontSize: 9,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final String difficulty;

  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final List<Puzzle> puzzles;
  int current = 0;
  int score = 0;
  int correctAnswers = 0;
  final Map<String, int> categoryTotals = {};
  final Map<String, int> categoryCorrect = {};
  String? selectedAnswer;
  bool answered = false;

  int get total => widget.difficulty == 'Easy'
      ? 5
      : widget.difficulty == 'Medium'
          ? 7
          : 10;

  @override
  void initState() {
    super.initState();

    puzzles = PuzzleGenerator.generateRound(widget.difficulty, total);

    for (final puzzle in puzzles) {
      categoryTotals[puzzle.category] =
          (categoryTotals[puzzle.category] ?? 0) + 1;
      categoryCorrect.putIfAbsent(puzzle.category, () => 0);
    }
  }

  void selectAnswer(String answer) {
    if (answered) return;

    setState(() {
      selectedAnswer = answer;
      answered = true;

      if (answer == puzzles[current].answer) {
        correctAnswers++;
        final category = puzzles[current].category;
        categoryCorrect[category] = (categoryCorrect[category] ?? 0) + 1;
        score += widget.difficulty == 'Easy'
            ? 10
            : widget.difficulty == 'Medium'
                ? 15
                : 20;
      }
    });
  }

  void nextQuestion() {
    if (current == total - 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            score: score,
            correct: correctAnswers,
            total: total,
            difficulty: widget.difficulty,
            categoryTotals: Map<String, int>.from(categoryTotals),
            categoryCorrect: Map<String, int>.from(categoryCorrect),
          ),
        ),
      );
    } else {
      setState(() {
        current++;
        selectedAnswer = null;
        answered = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final puzzle = puzzles[current];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1020),
        title: const Text(
          'MINDQUEST',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.difficulty.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFFAC9FFF),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        'QUESTION ${current + 1} / $total',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (current + 1) / total,
                      minHeight: 8,
                      backgroundColor: Colors.white12,
                      color: const Color(0xFF9B8AFF),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF171E32),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              puzzle.icon,
                              color: puzzle.color,
                              size: 23,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                puzzle.category,
                                style: TextStyle(
                                  color: puzzle.color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          puzzle.question,
                          style: const TextStyle(
                            fontSize: 19,
                            height: 1.6,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'SELECT YOUR ANSWER',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 2,
                      color: Colors.white54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 13),
                  ...puzzle.options.map((option) {
                    final isSelected = selectedAnswer == option;
                    final isCorrect = option == puzzle.answer;

                    Color background = const Color(0xFF171E32);
                    Color border = Colors.white12;

                    if (answered && isCorrect) {
                      background = Colors.green.withValues(alpha: 0.15);
                      border = Colors.green;
                    } else if (answered && isSelected) {
                      background = Colors.red.withValues(alpha: 0.15);
                      border = Colors.redAccent;
                    } else if (isSelected) {
                      background = const Color(0xFF8B7CFF)
                          .withValues(alpha: 0.2);
                      border = const Color(0xFF9B8AFF);
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 11),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => selectAnswer(option),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            color: background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              if (answered && isCorrect)
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                )
                              else if (answered && isSelected)
                                const Icon(
                                  Icons.cancel,
                                  color: Colors.redAccent,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  if (answered) ...[
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: selectedAnswer == puzzle.answer
                            ? Colors.green.withValues(alpha: 0.12)
                            : Colors.orange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: selectedAnswer == puzzle.answer
                              ? Colors.green.withValues(alpha: 0.5)
                              : Colors.orange.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedAnswer == puzzle.answer
                                ? 'CORRECT! WELL DONE.'
                                : 'NOT QUITE! KEEP LEARNING.',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(puzzle.explanation),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: FilledButton(
                        onPressed: nextQuestion,
                        child: Text(
                          current == total - 1
                              ? 'VIEW RESULTS'
                              : 'NEXT QUESTION  →',
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 25),
                  Center(
                    child: Text(
                      'CURRENT SCORE: $score',
                      style: const TextStyle(
                        color: Colors.white54,
                        letterSpacing: 2,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  final int score;
  final int correct;
  final int total;
  final String difficulty;
  final Map<String, int> categoryTotals;
  final Map<String, int> categoryCorrect;

  const ResultScreen({
    super.key,
    required this.score,
    required this.correct,
    required this.total,
    required this.difficulty,
    required this.categoryTotals,
    required this.categoryCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (correct / total * 100).round();

    final message = percentage >= 80
        ? 'Outstanding detective work!'
        : percentage >= 50
            ? 'Great effort! Keep improving.'
            : 'Every mystery is a chance to learn!';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                children: [
                  const Icon(
                    Icons.emoji_events,
                    size: 90,
                    color: Color(0xFFFFC76B),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'CHALLENGE COMPLETE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 35),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: const Color(0xFF171E32),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'YOUR SCORE',
                          style: TextStyle(
                            color: Colors.white60,
                            letterSpacing: 3,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '$score',
                          style: const TextStyle(
                            fontSize: 58,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFAC9FFF),
                          ),
                        ),
                        const Text(
                          'POINTS',
                          style: TextStyle(
                            color: Colors.white54,
                            letterSpacing: 2,
                          ),
                        ),
                        const Divider(height: 35),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceAround,
                          children: [
                            _stat('CORRECT', '$correct / $total'),
                            _stat('ACCURACY', '$percentage%'),
                            _stat('LEVEL', difficulty),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _categoryPerformance(),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: FilledButton(
                      onPressed: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HomeScreen(),
                        ),
                        (route) => false,
                      ),
                      child: const Text('PLAY AGAIN  →'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('BACK'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryPerformance() {
    const categoryColors = <String, Color>{
      'CRITICAL THINKING': Color(0xFF9B8AFF),
      'MATHEMATICAL REASONING': Color(0xFF50D6C2),
      'SCIENTIFIC REASONING': Color(0xFFFFB65C),
      'LANGUAGE SKILLS': Color(0xFFFF7F9E),
    };

    final categories = categoryTotals.keys.toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF171E32),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CATEGORY PERFORMANCE',
            style: TextStyle(
              color: Colors.white60,
              letterSpacing: 2,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ...categories.map((category) {
            final attempted = categoryTotals[category] ?? 0;
            final correctInCategory = categoryCorrect[category] ?? 0;
            final accuracy = attempted == 0 ? 0.0 : correctInCategory / attempted;
            final color = categoryColors[category] ?? const Color(0xFFAC9FFF);

            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category,
                          style: const TextStyle(
                            fontSize: 10,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '$correctInCategory / $attempted',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: accuracy,
                      minHeight: 7,
                      backgroundColor: Colors.white12,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${(accuracy * 100).round()}% accuracy',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: Colors.white54,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}
