import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0F172A),
  ));
  runApp(const QuizArenaApp(title: ''));
}

// --- Theme & Configuration ---
class AppColors {
  static const Color bg = Color(0xFF0F172A);
  static const Color glassWhite = Color(0x0DFFFFFF);
  static const Color textMain = Colors.white;
  static const Color textSec = Colors.white70;
  static const Color glassBorder = Color(0x1AFFFFFF);
  static const Color html = Colors.orangeAccent;
  static const Color css = Colors.blueAccent;
  static const Color java = Colors.redAccent;
  static const Color flutter = Colors.cyanAccent;

  static const Color easy = Color(0xFF10B981);
  static const Color medium = Color(0xFFF59E0B);
  static const Color hard = Color(0xFFEF4444);
}

enum QuizScreen { normal, medium, hard }

extension DifficultyExtension on QuizScreen {
  String get name => toString().split('.').last.toUpperCase();
  int get timerDuration => this == QuizScreen.hard ? 10 : (this == QuizScreen.medium ? 20 : 30);
  Color get color => this == QuizScreen.hard ? AppColors.hard : (this == QuizScreen.medium ? AppColors.medium : AppColors.easy);
}

class Question {
  final String text;
  final List<String> options;
  final int correctAnswerIndex;
  Question({required this.text, required this.options, required this.correctAnswerIndex});
}

// --- FULL DATA BANK ---
final Map<String, Map<QuizScreen, List<Question>>> quizData = {
  "HTML": {
    QuizScreen.normal: [
      Question(text: "What does HTML stand for?", options: ["Hyper Text Markup Language", "High Tech Modern Language", "Hyper Tabular Main Log", "None"], correctAnswerIndex: 0),
      Question(text: "Which tag is used for the biggest heading?", options: ["<h6>", "<head>", "<h1>", "<header>"], correctAnswerIndex: 2),
      Question(text: "Who is making the Web standards?", options: ["Google", "The W3C", "Microsoft", "Mozilla"], correctAnswerIndex: 1),
      Question(text: "Correct element for a line break?", options: ["<break>", "<lb>", "<br>", "<b>"], correctAnswerIndex: 2),
      Question(text: "Which is the container for all visible parts?", options: ["<head>", "<body>", "<html>", "<main>"], correctAnswerIndex: 1),
    ],
    QuizScreen.medium: [
      Question(text: "Which HTML element specifies a footer?", options: ["<bottom>", "<footer>", "<section>", "<aside>"], correctAnswerIndex: 1),
      Question(text: "Which attribute defines mandatory input?", options: ["validate", "placeholder", "required", "form-check"], correctAnswerIndex: 2),
      Question(text: "Input type for a slider control?", options: ["controls", "slider", "range", "search"], correctAnswerIndex: 2),
      Question(text: "Element for scalar measurement?", options: ["<measure>", "<range>", "<meter>", "<gauge>"], correctAnswerIndex: 2),
      Question(text: "How to create a hyperlink?", options: ["<a>URL</a>", "<a href='url'>Google</a>", "<a name=''>Google</a>", "<url>Google</url>"], correctAnswerIndex: 1),
    ],
    QuizScreen.hard: [
      Question(text: "End tag character?", options: ["*", "<", "/", "^"], correctAnswerIndex: 2),
      Question(text: "What does <map> tag do?", options: ["Navigation", "Image Maps", "Google Maps", "Coordinates"], correctAnswerIndex: 1),
      Question(text: "Draw graphics via scripting?", options: ["<draw>", "<canvas>", "<svg>", "<graphic>"], correctAnswerIndex: 1),
      Question(text: "Attribute to group form controls?", options: ["<group>", "<fieldset>", "<table>", "<form-group>"], correctAnswerIndex: 1),
      Question(text: "What does 'async' do in script tag?", options: ["Runs in background", "Delays script", "Loads synchronously", "None"], correctAnswerIndex: 0),
    ],
  },
  "CSS": {
    QuizScreen.normal: [
      Question(text: "What does CSS stand for?", options: ["Creative Style Sheets", "Cascading Style Sheets", "Computer Style Sheets", "Colorful Style Sheets"], correctAnswerIndex: 1),
      Question(text: "Refer to external style sheet?", options: ["In <body>", "At the end", "In <head>", "After <html>"], correctAnswerIndex: 2),
      Question(text: "Tag for internal style sheet?", options: ["<css>", "<script>", "<style>", "<design>"], correctAnswerIndex: 2),
      Question(text: "Define inline styles?", options: ["font", "styles", "class", "style"], correctAnswerIndex: 3),
      Question(text: "Correct CSS syntax?", options: ["{body:color=black;}", "body {color: black;}", "body:color=black;", "{body;color:black;}"], correctAnswerIndex: 1),
    ],
    QuizScreen.medium: [
      Question(text: "Select element with ID 'demo'?", options: [".demo", "demo", "#demo", "*demo"], correctAnswerIndex: 2),
      Question(text: "Property for background color?", options: ["color", "bgcolor", "background-color", "bg-style"], correctAnswerIndex: 2),
      Question(text: "Select specific class?", options: ["#", ".", "*", "class:"], correctAnswerIndex: 1),
      Question(text: "Change font family?", options: ["font-style", "font-weight", "font-family", "font-type"], correctAnswerIndex: 2),
      Question(text: "Control text size?", options: ["font-style", "text-size", "font-size", "text-style"], correctAnswerIndex: 2),
    ],
    QuizScreen.hard: [
      Question(text: "Default position value?", options: ["relative", "fixed", "absolute", "static"], correctAnswerIndex: 3),
      Question(text: "Property for left margin?", options: ["padding-left", "margin-left", "indent", "spacing"], correctAnswerIndex: 1),
      Question(text: "Select all 'p' inside 'div'?", options: ["div p", "div.p", "div + p", "div > p"], correctAnswerIndex: 0),
      Question(text: "Make text bold?", options: ["font:bold;", "style:bold;", "font-weight:bold;", "text:bold;"], correctAnswerIndex: 2),
      Question(text: "Inner space property?", options: ["margin", "spacing", "padding", "border-spacing"], correctAnswerIndex: 2),
    ],
  },
  "JAVA": {
    QuizScreen.normal: [
      Question(text: "Output 'Hello World'?", options: ["print()", "Console.Write()", "System.out.println()", "echo()"], correctAnswerIndex: 2),
      Question(text: "Java is short for JS?", options: ["True", "False", "Both same", "None"], correctAnswerIndex: 1),
      Question(text: "Single line comment?", options: ["#", "//", "/*", "--"], correctAnswerIndex: 1),
      Question(text: "Data type for text?", options: ["String", "txt", "myString", "string"], correctAnswerIndex: 0),
      Question(text: "Numeric variable value 5?", options: ["x=5", "int x=5", "num x=5", "float x=5"], correctAnswerIndex: 1),
    ],
    QuizScreen.medium: [
      Question(text: "Method for string length?", options: ["getSize()", "length()", "len()", "getCount()"], correctAnswerIndex: 1),
      Question(text: "Comparison operator?", options: ["=", "<>", "==", "><"], correctAnswerIndex: 2),
      Question(text: "Create a method?", options: ["methodName[]", "methodName()", "(methodName)", "methodName{}"], correctAnswerIndex: 1),
      Question(text: "Keyword for class?", options: ["className", "class", "struct", "myClass"], correctAnswerIndex: 1),
      Question(text: "Declare an array?", options: ["()", "{}", "[]", "<>"], correctAnswerIndex: 2),
    ],
    QuizScreen.hard: [
      Question(text: "Create object of MyClass?", options: ["class obj = new MyClass()", "MyClass obj = new MyClass()", "new obj = MyClass()", "Object obj = MyClass()"], correctAnswerIndex: 1),
      Question(text: "Modifier for same-class only?", options: ["public", "protected", "internal", "private"], correctAnswerIndex: 3),
      Question(text: "Keyword to import package?", options: ["get", "using", "import", "include"], correctAnswerIndex: 2),
      Question(text: "Keyword to inherit?", options: ["implements", "extends", "inherits", "using"], correctAnswerIndex: 1),
      Question(text: "No-return method type?", options: ["int", "null", "void", "empty"], correctAnswerIndex: 2),
    ],
  },
  "FLUTTER": {
    QuizScreen.normal: [
      Question(text: "Language for Flutter?", options: ["Java", "Kotlin", "Dart", "Swift"], correctAnswerIndex: 2),
      Question(text: "Developer of Flutter?", options: ["Facebook", "Microsoft", "Google", "Adobe"], correctAnswerIndex: 2),
      Question(text: "Types of widgets?", options: ["Basic/Advanced", "Stateful/Stateless", "Static/Dynamic", "UI/Logic"], correctAnswerIndex: 1),
      Question(text: "Repeating content widget?", options: ["Column", "ListView", "Stack", "Row"], correctAnswerIndex: 1),
      Question(text: "Check setup errors?", options: ["flutter test", "flutter doctor", "flutter help", "flutter run"], correctAnswerIndex: 1),
    ],
    QuizScreen.medium: [
      Question(text: "File for dependencies?", options: ["main.dart", "pubspec.yaml", "config.json", "assets.xml"], correctAnswerIndex: 1),
      Question(text: "Root widget of most apps?", options: ["Scaffold", "MaterialApp", "Container", "Column"], correctAnswerIndex: 1),
      Question(text: "Structural layout widget?", options: ["Column", "Body", "Scaffold", "Stack"], correctAnswerIndex: 2),
      Question(text: "Build method parameter?", options: ["Global", "BuildContext", "Constructor", "Inherit"], correctAnswerIndex: 1),
      Question(text: "Detect touches?", options: ["Touch", "GestureDetector", "ClickListener", "Input"], correctAnswerIndex: 1),
    ],
    QuizScreen.hard: [
      Question(text: "What is Tree Shaking?", options: ["Animation", "Removing unused code", "Memory management", "Rebuilding"], correctAnswerIndex: 1),
      Question(text: "NOT a state management?", options: ["Provider", "Bloc", "GetX", "HTTP"], correctAnswerIndex: 3),
      Question(text: "Hot Reload vs Restart?", options: ["No diff", "Reload maintains state", "Restart faster", "Reload loses state"], correctAnswerIndex: 1),
      Question(text: "What are 'Keys' for?", options: ["Security", "Database", "Identifying widgets", "Routing"], correctAnswerIndex: 2),
      Question(text: "Run once on creation?", options: ["build()", "initState()", "dispose()", "setState()"], correctAnswerIndex: 1),
    ],
  },
};

// --- Custom Core Custom Components ---
class GlassContainer extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final EdgeInsetsGeometry? padding;

  const GlassContainer({
    super.key,
    required this.child,
    required this.borderColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColors.glassWhite,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }
}

class ScaleOnTap extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const ScaleOnTap({super.key, required this.child, required this.onTap});

  @override
  State<ScaleOnTap> createState() => _ScaleOnTapState();
}

class _ScaleOnTapState extends State<ScaleOnTap> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderColor: AppColors.glassBorder,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: AppColors.textSec.withOpacity(0.6)),
          ),
        ],
      ),
    );
  }
}

// --- Main App ---
class QuizArenaApp extends StatelessWidget {
  const QuizArenaApp({super.key, required String title});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bg,
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
      ),
      home: const CategorySelectionScreen(),
    );
  }
}

// 1. Category Selection Screen
class CategorySelectionScreen extends StatefulWidget {
  const CategorySelectionScreen({super.key});
  @override
  State<CategorySelectionScreen> createState() => _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _allCategories = const [
    {"name": "HTML", "color": AppColors.html, "icon": Icons.html_rounded},
    {"name": "CSS", "color": AppColors.css, "icon": Icons.css_rounded},
    {"name": "JAVA", "color": AppColors.java, "icon": Icons.code},
    {"name": "FLUTTER", "color": AppColors.flutter, "icon": Icons.flutter_dash},
  ];

  List<Map<String, dynamic>> _filteredCategories = [];

  @override
  void initState() {
    super.initState();
    _filteredCategories = List.from(_allCategories);
  }

  void _runFilter(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCategories = List.from(_allCategories);
      } else {
        _filteredCategories = _allCategories
            .where((cat) => cat["name"].toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome back,",
                          style: TextStyle(color: AppColors.textSec.withOpacity(0.6), fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Developer",
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [Colors.cyanAccent.withOpacity(0.5), Colors.purpleAccent.withOpacity(0.5)]),
                      ),
                      child: const CircleAvatar(
                        radius: 22,
                        backgroundColor: Color(0xFF1E293B),
                        child: Text("D", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 25),
                GlassContainer(
                  borderColor: AppColors.glassBorder,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _runFilter,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    decoration: const InputDecoration(
                      hintText: "Search your quiz module...",
                      hintStyle: TextStyle(color: Colors.white38, fontSize: 15),
                      border: InputBorder.none,
                      icon: Icon(Icons.search_rounded, color: Colors.cyanAccent, size: 22),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(child: _StatItem(label: "Quizzes", value: "60", color: Colors.cyanAccent, icon: Icons.quiz_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatItem(label: "Accuracy", value: "85%", color: Colors.orangeAccent, icon: Icons.bolt_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatItem(label: "Points", value: "1.2k", color: Colors.purpleAccent, icon: Icons.stars_outlined)),
                  ],
                ),
                const SizedBox(height: 35),
                const Text(
                  "Explore Categories",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                ),
                const SizedBox(height: 20),
                _filteredCategories.isEmpty
                    ? const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Text("No Match Found!", style: TextStyle(color: Colors.white38, fontSize: 16, fontWeight: FontWeight.w500)),
                  ),
                )
                    : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: _filteredCategories.length,
                  itemBuilder: (context, index) {
                    final cat = _filteredCategories[index];
                    return ScaleOnTap(
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => DifficultySelectionScreen(categoryName: cat['name'], categoryColor: cat['color']),
                      )),
                      child: GlassContainer(
                        borderColor: cat['color'].withOpacity(0.25),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              colors: [cat['color'].withOpacity(0.08), Colors.transparent],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                right: -10,
                                bottom: -10,
                                child: Icon(cat['icon'], size: 80, color: cat['color'].withOpacity(0.04)),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: cat['color'].withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Icon(cat['icon'], size: 28, color: cat['color']),
                                    ),
                                    const Spacer(),
                                    Text(
                                      cat['name'],
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "5 Questions",
                                      style: TextStyle(fontSize: 12, color: AppColors.textSec.withOpacity(0.5)),
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 76,
      margin: const EdgeInsets.only(bottom: 24, left: 24, right: 24),
      child: GlassContainer(
        borderColor: Colors.white.withOpacity(0.08),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.grid_view_rounded, 0),
            _navItem(Icons.leaderboard_rounded, 1),
            _navItem(Icons.assignment_turned_in_rounded, 2),
            _navItem(Icons.settings_rounded, 3),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, int index) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isSelected ? Colors.cyanAccent : Colors.white38, size: 24),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 4,
            width: isSelected ? 16 : 0,
            decoration: BoxDecoration(
              color: Colors.cyanAccent,
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(color: Colors.cyanAccent.withOpacity(0.4), blurRadius: 8, spreadRadius: 1),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// 2. Difficulty Selection Screen
class DifficultySelectionScreen extends StatelessWidget {
  final String categoryName;
  final Color categoryColor;
  const DifficultySelectionScreen({super.key, required this.categoryName, required this.categoryColor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            onPressed: () => Navigator.pop(context)
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(categoryName, style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: categoryColor, letterSpacing: -1)),
            const Text(
              "Select Difficulty Level",
              style: TextStyle(fontSize: 18, color: AppColors.textSec),
            ),
            const SizedBox(height: 40),
            ...QuizScreen.values.map((d) => _buildLevelCard(context, d)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(BuildContext context, QuizScreen difficulty) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ScaleOnTap(
        onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => QuizArenaScreen(categoryName: categoryName, difficulty: difficulty),
        )),
        child: GlassContainer(
          borderColor: difficulty.color.withOpacity(0.3),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: difficulty.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.bolt, color: difficulty.color, size: 26),
              ),
              const SizedBox(width: 20),
              Text(
                  difficulty.name,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: difficulty.color, letterSpacing: 0.5)
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_ios, size: 16, color: difficulty.color.withOpacity(0.7)),
            ],
          ),
        ),
      ),
    );
  }
}

// 3. Quiz Arena Screen
class QuizArenaScreen extends StatefulWidget {
  final String categoryName;
  final QuizScreen difficulty;
  const QuizArenaScreen({super.key, required this.categoryName, required this.difficulty});
  @override
  State<QuizArenaScreen> createState() => _QuizArenaScreenState();
}

class _QuizArenaScreenState extends State<QuizArenaScreen> {
  late List<Question> _questions;
  int _currentIndex = 0;
  int _score = 0;
  int _seconds = 0;
  Timer? _timer;
  bool _answered = false;
  int _selectedIdx = -1;

  @override
  void initState() {
    super.initState();
    _questions = quizData[widget.categoryName]?[widget.difficulty] ?? [];
    _seconds = widget.difficulty.timerDuration;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds > 0) {
        if (mounted) setState(() => _seconds--);
      } else {
        _handleAnswer(-1);
      }
    });
  }

  void _handleAnswer(int idx) {
    if (_answered) return;
    _timer?.cancel();
    if (mounted) {
      setState(() {
        _selectedIdx = idx;
        _answered = true;
        if (idx != -1 && idx == _questions[_currentIndex].correctAnswerIndex) _score++;
      });
    }
    Future.delayed(const Duration(milliseconds: 1500), () => _nextQuestion());
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      if (!mounted) return;
      setState(() {
        _currentIndex++;
        _selectedIdx = -1;
        _answered = false;
        _seconds = widget.difficulty.timerDuration;
      });
      _startTimer();
    } else {
      _quitToResult();
    }
  }

  void _quitToResult() {
    _timer?.cancel();
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => QuickResult(score: _score, total: _questions.length),
    ));
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) return const Scaffold(body: Center(child: Text("Coming Soon...")));
    final q = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.pop(context)
        ),
        title: Text("${widget.categoryName} Quiz", style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
                color: widget.difficulty.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: widget.difficulty.color.withOpacity(0.3))
            ),
            child: Center(
              child: Text(
                  "$_seconds s",
                  style: TextStyle(color: widget.difficulty.color, fontWeight: FontWeight.bold, fontSize: 16)
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Question ${_currentIndex + 1} of ${_questions.length}", style: const TextStyle(color: AppColors.textSec)),
                Text("${((_currentIndex + 1) / _questions.length * 100).toInt()}%", style: TextStyle(color: widget.difficulty.color, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / _questions.length,
                backgroundColor: AppColors.glassWhite,
                color: widget.difficulty.color,
                minHeight: 8,
              ),
            ),
            const Spacer(),
            GlassContainer(
              borderColor: AppColors.glassBorder,
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                    q.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.4)
                ),
              ),
            ),
            const Spacer(),
            ...List.generate(q.options.length, (i) => _buildOption(i, q.options[i], q.correctAnswerIndex)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(int i, String text, int correct) {
    Color bColor = AppColors.glassBorder;
    Color fillColor = AppColors.glassWhite;

    if (_answered) {
      if (i == correct) {
        bColor = AppColors.easy;
        fillColor = AppColors.easy.withOpacity(0.15);
      } else if (i == _selectedIdx) {
        bColor = AppColors.hard;
        fillColor = AppColors.hard.withOpacity(0.15);
      }
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: () => _handleAnswer(i),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: bColor, width: 1.5),
              ),
              child: Row(
                children: [
                  Expanded(
                      child: Text(
                          text,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)
                      )
                  ),
                  if (_answered && i == correct)
                    const Icon(Icons.check_circle_rounded, color: AppColors.easy)
                  else if (_answered && i == _selectedIdx)
                    const Icon(Icons.cancel_rounded, color: AppColors.hard)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// 4. Quick Result Screen
class QuickResult extends StatelessWidget {
  final int score;
  final int total;
  const QuickResult({super.key, required this.score, required this.total});

  @override
  Widget build(BuildContext context) {
    final double percent = (score / total) * 100;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "QUIZ COMPLETED",
                style: TextStyle(fontSize: 16, letterSpacing: 4, color: AppColors.textSec, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 180,
                    width: 180,
                    child: CircularProgressIndicator(
                      value: score / total,
                      strokeWidth: 12,
                      color: percent >= 50 ? AppColors.easy : AppColors.hard,
                      backgroundColor: AppColors.glassWhite,
                    ),
                  ),
                  Text(
                    "${percent.toInt()}%",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ]
              ),
              const SizedBox(height: 40),
              GlassContainer(
                borderColor: AppColors.glassBorder,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                child: Column(
                  children: [
                    Text(
                      percent >= 50 ? "Excellent Job!" : "Keep Practicing!",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: percent >= 50 ? AppColors.easy : AppColors.medium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "You scored $score out of $total questions correctly.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, color: AppColors.textSec),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              ScaleOnTap(
                onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const CategorySelectionScreen()),
                      (route) => false,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.cyanAccent, Colors.blueAccent]),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.cyanAccent.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: const Text(
                    "Back to Dashboard",
                    style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}