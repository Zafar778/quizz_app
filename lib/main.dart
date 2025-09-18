import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

void main() => runApp(const QuizApp());

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StartPage(),
    );
  }
}

/// ---------------- START PAGE ----------------
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  final TextEditingController nameCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.purpleAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Quiz App",
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 30),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    hintText: "Ismingizni kiriting",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15)),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20))),
                  onPressed: () {
                    if (nameCtrl.text.isNotEmpty) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  CategoryPage(playerName: nameCtrl.text)));
                    }
                  },
                  child: const Text("Boshlash",
                      style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------------- CATEGORY PAGE ----------------
class CategoryPage extends StatelessWidget {
  final String playerName;
  const CategoryPage({super.key, required this.playerName});

  @override
  Widget build(BuildContext context) {
    final categories = ["Flutter", "Dart", "IT umumiy"];
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kategoriya tanlang"),
        backgroundColor: Colors.purple,
      ),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (ctx, i) {
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(categories[i],
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => QuizPage(
                          category: categories[i],
                          playerName: playerName,
                        )));
              },
            ),
          );
        },
      ),
    );
  }
}

/// ---------------- QUIZ PAGE ----------------
class QuizPage extends StatefulWidget {
  final String category;
  final String playerName;
  const QuizPage({super.key, required this.category, required this.playerName});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int currentQuestion = 0;
  int score = 0;
  int? selectedAnswer;
  Timer? timer;
  int timeLeft = 15;
  int skipChances = 2;
  int jokerChances = 1;
  List<int> hiddenOptions = [];
  late List<Map<String, Object>> questions;

  final Map<String, List<Map<String, Object>>> allQuestions = {
    "Flutter": [
      {
        'question': 'Flutter nima?',
        'answers': [
          'Dasturlash tili',
          'Framework',
          'Operatsion tizim',
          'Brauzer'
        ],
        'correct': 1,
      },
      {
        'question': 'Flutter ilovasi qaysi til bilan yoziladi?',
        'answers': ['Kotlin', 'Swift', 'Dart', 'Java'],
        'correct': 2,
      },
      {
        'question': 'Flutterda UI qaysi widget asosida tuziladi?',
        'answers': ['StatelessWidget', 'StatefulWidget', 'Container', 'Scaffold'],
        'correct': 0,
      },
      {
        'question': 'Flutter ilovalari qaysi platformalarda ishlaydi?',
        'answers': ['Android', 'iOS', 'Veb', 'Barchasi'],
        'correct': 3,
      },
      {
        'question': 'setState() nima uchun ishlatiladi?',
        'answers': [
          'UI ni yangilash',
          'Xatolik chiqarish',
          'Class yaratish',
          'Database ulash'
        ],
        'correct': 0,
      },
    ],
    "Dart": [
      {
        'question': 'Dart kim tomonidan ishlab chiqilgan?',
        'answers': ['Google', 'Facebook', 'Microsoft', 'Apple'],
        'correct': 0,
      },
      {
        'question': 'Dart nimaga ishlatiladi?',
        'answers': [
          'Mobil ilovalar',
          'Veb sayt',
          'Server',
          'Barchasi'
        ],
        'correct': 3,
      },
      {
        'question': 'var, final, const farqi nimada?',
        'answers': [
          'Hech qanday farq yo‘q',
          'final o‘zgarmas, const kompilyatsiyada',
          'var doim global',
          'const faqat string uchun'
        ],
        'correct': 1,
      },
      {
        'question': 'Dartda Future nimaga kerak?',
        'answers': [
          'Async ishlash uchun',
          'Database yaratish uchun',
          'Klass tuzish uchun',
          'UI bezash uchun'
        ],
        'correct': 0,
      },
      {
        'question': 'Dartda null safety nimani anglatadi?',
        'answers': [
          'Null qiymatlar bilan xavfsiz ishlash',
          'Xavfsizlik devori',
          'Login tizimi',
          'Versiya nazorati'
        ],
        'correct': 0,
      },
    ],
    "IT umumiy": [
      {
        'question': 'HTML nima?',
        'answers': [
          'Programma tili',
          'Belgilash tili',
          'Framework',
          'Database'
        ],
        'correct': 1,
      },
      {
        'question': 'CSS nimaga ishlatiladi?',
        'answers': [
          'Veb dizayn',
          'Backend',
          'Database',
          'Server sozlash'
        ],
        'correct': 0,
      },
      {
        'question': 'Git nimaga ishlatiladi?',
        'answers': [
          'Versiya nazorati',
          'Grafika',
          'O‘yin yaratish',
          'Test qilish'
        ],
        'correct': 0,
      },
      {
        'question': 'SQL nimaga kerak?',
        'answers': [
          'Ma’lumotlar bazasi',
          'UI yaratish',
          'Server sozlash',
          'API chaqirish'
        ],
        'correct': 0,
      },
      {
        'question': 'Kompilyator va interpretator farqi?',
        'answers': [
          'Kompilyator kodni biryo‘la tarjima qiladi',
          'Interpretator kodni qadam-baqadam bajaradi',
          'Ikkisi ham xuddi bir xil',
          '1 va 2 javob to‘g‘ri'
        ],
        'correct': 3,
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    questions = List.from(allQuestions[widget.category]!);
    questions.shuffle(Random());
    startTimer();
  }

  void startTimer() {
    timer?.cancel();
    timeLeft = 15;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (timeLeft > 0) {
        setState(() => timeLeft--);
      } else {
        nextQuestion(false);
      }
    });
  }

  void checkAnswer(int index) {
    setState(() => selectedAnswer = index);
    if (index == questions[currentQuestion]['correct']) {
      int bonus = timeLeft > 10 ? 5 : 0;
      score += 10 + bonus;
    }
    Future.delayed(const Duration(seconds: 1), () {
      nextQuestion(true);
    });
  }

  void nextQuestion(bool answered) {
    hiddenOptions.clear();
    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion++;
        selectedAnswer = null;
      });
      startTimer();
    } else {
      timer?.cancel();
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => ResultPage(
                  score: score,
                  total: questions.length * 10,
                  playerName: widget.playerName)));
    }
  }

  void useSkip() {
    if (skipChances > 0) {
      setState(() => skipChances--);
      nextQuestion(false);
    }
  }

  void useJoker() {
    if (jokerChances > 0) {
      int correct = questions[currentQuestion]['correct'] as int;
      List<int> wrongs = List.generate(
          (questions[currentQuestion]['answers'] as List).length, (i) => i)
          .where((i) => i != correct)
          .toList();
      wrongs.shuffle();
      setState(() {
        hiddenOptions = wrongs.take(2).toList();
        jokerChances--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var question = questions[currentQuestion];
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.category} Quiz"),
        backgroundColor: Colors.purple,
        actions: [
          TextButton(
              onPressed: useSkip,
              child: Text("Skip($skipChances)",
                  style: const TextStyle(color: Colors.white))),
          TextButton(
              onPressed: useJoker,
              child: Text("50/50($jokerChances)",
                  style: const TextStyle(color: Colors.white))),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LinearProgressIndicator(
            value: (currentQuestion + 1) / questions.length,
            color: Colors.purple,
            backgroundColor: Colors.grey[300],
          ),
          const SizedBox(height: 10),
          Text("Vaqt: $timeLeft s",
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Card(
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                question['question'] as String,
                style:
                const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...(question['answers'] as List<String>).asMap().entries.map((entry) {
            int index = entry.key;
            String text = entry.value;
            if (hiddenOptions.contains(index)) return const SizedBox();
            Color btnColor = Colors.white;
            if (selectedAnswer != null) {
              if (index == question['correct']) {
                btnColor = Colors.green;
              } else if (index == selectedAnswer) {
                btnColor = Colors.red;
              }
            }
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: btnColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.all(15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                onPressed: selectedAnswer == null ? () => checkAnswer(index) : null,
                child: Text(text, style: const TextStyle(fontSize: 18)),
              ),
            );
          }),
        ]),
      ),
    );
  }
}

/// ---------------- RESULT PAGE ----------------
class ResultPage extends StatefulWidget {
  final int score;
  final int total;
  final String playerName;
  const ResultPage(
      {super.key,
        required this.score,
        required this.total,
        required this.playerName});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  int? bestScore;

  @override
  void initState() {
    super.initState();
    loadBestScore();
  }

  Future<void> loadBestScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      bestScore = prefs.getInt("bestScore") ?? 0;
    });
    if (widget.score > (bestScore ?? 0)) {
      await prefs.setInt("bestScore", widget.score);
      setState(() {
        bestScore = widget.score;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueAccent, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("${widget.playerName}, Sizning natijangiz:",
                      style: const TextStyle(fontSize: 24, color: Colors.white)),
                  const SizedBox(height: 15),
                  Text("${widget.score} / ${widget.total}",
                      style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 20),
                  if (bestScore != null)
                    Text("Eng yuqori ball: $bestScore",
                        style: const TextStyle(fontSize: 22, color: Colors.yellow)),
                  const SizedBox(height: 30),
                  SizedBox(
                    height: 200,
                    child: PieChart(PieChartData(sections: [
                      PieChartSectionData(
                          value: widget.score.toDouble(),
                          title: "To‘g‘ri",
                          color: Colors.green,
                          radius: 60),
                      PieChartSectionData(
                          value: (widget.total - widget.score).toDouble(),
                          title: "Noto‘g‘ri",
                          color: Colors.red,
                          radius: 60),
                    ])),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20))),
                    onPressed: () {
                      Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (_) => const StartPage()));
                    },
                    child: const Text("Qayta boshlash",
                        style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
          ),
        ));
  }
}
