import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LearnScreen extends StatefulWidget {
  @override
  State<LearnScreen> createState() => _LearnScreenState();
}
class LessonVisual extends StatefulWidget {
  final int lessonIndex;

  const LessonVisual({super.key, required this.lessonIndex});

  @override
  State<LessonVisual> createState() => _LessonVisualState();
}

class _LessonVisualState extends State<LessonVisual>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant LessonVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lessonIndex != widget.lessonIndex) {
      controller.reset();
      controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget buildSudokuGrid() {
  return Center(
    child: Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        color: Color(0xFFEAF4FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade300, width: 2),
      ),
      child: GridView.builder(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: 81,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 9,
        ),
        itemBuilder: (_, i) {
          bool showNumber = i % 11 == 0 || i % 7 == 0;

          return Container(
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: ((i + 1) % 3 == 0)
                      ? Colors.blue.shade400
                      : Colors.blue.shade100,
                  width: ((i + 1) % 3 == 0) ? 1.5 : 0.5,
                ),
                bottom: BorderSide(
                  color: (((i ~/ 9) + 1) % 3 == 0)
                      ? Colors.blue.shade400
                      : Colors.blue.shade100,
                  width: (((i ~/ 9) + 1) % 3 == 0) ? 1.5 : 0.5,
                ),
              ),
            ),
            child: Center(
              child: Text(
                showNumber ? "${(i % 9) + 1}" : "",
                style: TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

  Widget buildRuleHighlight() {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        return Container(
          padding: EdgeInsets.all(12),
          child: GridView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: 81,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 9,
            ),
            itemBuilder: (_, i) {
              bool highlight = false;

              if (widget.lessonIndex == 1) {
                highlight = i ~/ 9 == 2;
              }

              return Container(
                margin: EdgeInsets.all(1),
                color: highlight
                    ? Colors.blue.withOpacity(controller.value)
                    : Colors.white,
              );
            },
          ),
        );
      },
    );
  }
  Widget buildBoardScan() {
  return AnimatedBuilder(
    animation: controller,
    builder: (_, __) {
      return Stack(
        children: [
          buildSudokuGrid(),
          Positioned(
            top: controller.value * 180,
            left: 0,
            right: 0,
            child: Container(
              height: 20,
              color: Colors.blue.withOpacity(0.2),
            ),
          ),
        ],
      );
    },
  );
}

Widget buildElimination() {
  List<String> nums = ["1", "2", "3", "4", "5", "6", "7", "8", "9"];

  return Wrap(
    spacing: 10,
    runSpacing: 10,
    children: nums.map((n) {
      bool eliminated = int.parse(n) < 8;
      return Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: eliminated ? Colors.red.shade100 : Colors.green.shade100,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            eliminated ? "✕" : n,
            style: TextStyle(fontSize: 20),
          ),
        ),
      );
    }).toList(),
  );
}

Widget buildHintAnimation() {
  return FadeTransition(
    opacity: controller,
    child: Center(
      child: Icon(
        Icons.lightbulb,
        size: 100,
        color: Colors.amber,
      ),
    ),
  );
}

Widget buildPencilMarks() {
  return Center(
    child: Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        color: Color(0xFFEAF4FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.blue.shade400,
          width: 2,
        ),
      ),
      child: GridView.count(
        crossAxisCount: 3,
        children: [
          "1 2 3",
          "4 5",
          "7 9",
          "1 4 7",
          "1 2 3\n4 5 6\n7 8 9",
          "2 3 6 9",
          "1 7 8",
          "5 6 8 9",
          "3 7 9",
        ].map((text) {
          return Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.blue.shade300,
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ),
  );
}

Widget buildSingleHighlight() {
  return Stack(
    children: [
      buildSudokuGrid(),
      Center(
        child: Container(
          width: 30,
          height: 30,
          color: Colors.green.withOpacity(0.5),
        ),
      ),
    ],
  );
}

Widget buildMistakeAnimation() {
  return AnimatedBuilder(
    animation: controller,
    builder: (_, __) {
      return Transform.translate(
        offset: Offset(controller.value * 10 - 5, 0),
        child: Center(
          child: Icon(
            Icons.close,
            size: 100,
            color: Colors.red,
          ),
        ),
      );
    },
  );
}

Widget buildDifficultyBars() {
  return Padding(
    padding: EdgeInsets.all(20),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        LinearProgressIndicator(value: 0.3),
        SizedBox(height: 20),
        LinearProgressIndicator(value: 0.6),
        SizedBox(height: 20),
        LinearProgressIndicator(value: 1.0),
      ],
    ),
  );
}

Widget buildCelebration() {
  return ScaleTransition(
    scale: Tween(begin: 0.8, end: 1.2).animate(controller),
    child: Center(
      child: Icon(
        Icons.emoji_events,
        size: 100,
        color: Colors.orange,
      ),
    ),
  );
}

  @override
Widget build(BuildContext context) {
  switch (widget.lessonIndex) {
    case 0:
      return buildSudokuGrid();

    case 1:
      return buildRuleHighlight();

    case 2:
      return buildBoardScan();

    case 3:
      return buildElimination();

    case 4:
      return buildHintAnimation();

    case 5:
      return buildPencilMarks();

    case 6:
      return buildSingleHighlight();

    case 7:
      return buildMistakeAnimation();

    case 8:
      return buildDifficultyBars();

    case 9:
      return buildCelebration();

    default:
      return SizedBox();
  }
}
}

class _LearnScreenState extends State<LearnScreen> {
  int currentLesson = 0;
  int currentStep = 0;
  Set<int> completedLessons = {};

  final List<Map<String, dynamic>> lessons = [
    {
      "title": "What is Sudoku?",
      "icon": Icons.grid_view,
      "steps": [
        {
          "message": "👋 Welcome! I'm your Sudoku guide. Let's start from the very beginning.",
          "detail": "Sudoku is a number puzzle played on a 9×9 grid. Don't worry — you don't need to be good at math!",
        },
        {
          "message": "🔢 The grid has 81 cells arranged in 9 rows and 9 columns.",
          "detail": "Some cells already have numbers filled in. Your job is to fill in the rest.",
        },
        {
          "message": "🎯 The goal is simple: fill every cell with a number from 1 to 9.",
          "detail": "But there's a rule — each number can only appear once in each row, column, and 3×3 box.",
        },
      ],
    },
    {
      "title": "The 3 Golden Rules",
      "icon": Icons.rule,
      "steps": [
        {
          "message": "📏 Rule 1: Each ROW must contain the numbers 1–9 with no repeats.",
          "detail": "Look across any row — you should see each number exactly once when the puzzle is complete.",
        },
        {
          "message": "📐 Rule 2: Each COLUMN must contain the numbers 1–9 with no repeats.",
          "detail": "Look down any column — same thing! Each number appears exactly once.",
        },
        {
          "message": "🟦 Rule 3: Each 3×3 BOX must contain the numbers 1–9 with no repeats.",
          "detail": "The 9×9 grid is divided into nine 3×3 boxes. Every box must also have each number once.",
        },
      ],
    },
    {
      "title": "Reading the Board",
      "icon": Icons.search,
      "steps": [
        {
          "message": "👀 Before placing a number, always scan the row, column, and box of that cell.",
          "detail": "This tells you which numbers are already used — and which ones are still available.",
        },
        {
          "message": "✏️ The given numbers (called 'clues') are already filled in and cannot be changed.",
          "detail": "Your entries go in the empty cells. The more clues a puzzle has, the easier it is!",
        },
        {
          "message": "💡 Start with cells that have the fewest possibilities — those are easiest to solve first.",
          "detail": "If only one number can fit in a cell, that's called a 'naked single' — place it right away!",
        },
      ],
    },
    {
      "title": "Your First Strategy: Elimination",
      "icon": Icons.highlight_off,
      "steps": [
        {
          "message": "🧠 Elimination is the most basic Sudoku technique. Here's how it works:",
          "detail": "Look at an empty cell. List numbers 1–9. Cross off any that already appear in the same row, column, or box.",
        },
        {
          "message": "✅ If only ONE number is left after elimination — that's your answer!",
          "detail": "Place it in the cell confidently. This is the safest way to solve Sudoku.",
        },
        {
          "message": "🔄 After placing a number, go back and re-eliminate for nearby cells.",
          "detail": "Every number you place removes possibilities for other cells. Keep scanning!",
        },
      ],
    },
    {
      "title": "Using Hints Wisely",
      "icon": Icons.lightbulb_outline,
      "steps": [
        {
          "message": "💡 Hints are your friend — especially when you're just starting out!",
          "detail": "Our app lets you use hints when you're stuck. Tap the hint button and we'll highlight a possible move.",
        },
        {
          "message": "🎓 Try to figure it out yourself first, then use a hint if you're really stuck.",
          "detail": "Hints cost you stars at the end of a level, but it's better to use one than to guess randomly!",
        },
        {
          "message": "⚠️ Never guess unless you're truly stuck. Wrong numbers cause a chain of mistakes.",
          "detail": "Sudoku is a logic puzzle — every answer can be figured out with patience and the right strategy.",
        },
      ],
    },
    {
      "title": "Pencil Marks (Notes)",
      "icon": Icons.edit_note,
      "steps": [
        {
          "message": "📝 Pencil marks are small candidate numbers you jot in a cell temporarily.",
          "detail": "Instead of guessing, write all possible numbers for a cell in tiny form. This keeps track of options.",
        },
        {
          "message": "🔍 As you fill in other cells, erase pencil marks that are no longer valid.",
          "detail": "For example, if you place a 5 in a row, remove all 5s from pencil marks in that row.",
        },
        {
          "message": "🏆 Advanced players use pencil marks constantly — it's not cheating, it's smart!",
          "detail": "Our app has a notes mode. Tap the pencil icon to switch between answer mode and notes mode.",
        },
      ],
    },
    {
      "title": "Naked Singles & Hidden Singles",
      "icon": Icons.looks_one,
      "steps": [
        {
          "message": "🎯 A 'Naked Single' is when only one number can go in a cell after elimination.",
          "detail": "Example: A cell's row has 1,2,3,4,5,6,8 and its column has 7 — the only option left is 9. Place it!",
        },
        {
          "message": "🕵️ A 'Hidden Single' is when a number can only go in ONE cell within a row, column, or box.",
          "detail": "Even if that cell has multiple candidates, if only one cell in a group can hold a particular number — place it there.",
        },
        {
          "message": "🚀 These two techniques alone can solve Easy and many Medium puzzles completely!",
          "detail": "Master naked and hidden singles first before moving on to advanced strategies.",
        },
      ],
    },
    {
      "title": "Avoiding Mistakes",
      "icon": Icons.error_outline,
      "steps": [
        {
          "message": "❌ Mistakes happen — but here's how to minimize them:",
          "detail": "Always double-check a cell against its row, column, AND box before placing a number.",
        },
        {
          "message": "🔁 If you're not 100% sure, use pencil marks instead of placing a final answer.",
          "detail": "Committing to a wrong answer early can break the entire puzzle. Take it slow!",
        },
        {
          "message": "🛠️ Our app tracks your mistakes. Fewer mistakes = more stars at the end!",
          "detail": "3 mistakes and you fail the level. Stay calm, think carefully, and trust the logic.",
        },
      ],
    },
    {
      "title": "Difficulty Levels Explained",
      "icon": Icons.bar_chart,
      "steps": [
        {
          "message": "🟢 Easy puzzles have lots of clues. They can be solved mostly with elimination.",
          "detail": "Start here! Easy levels build your confidence and teach you the basic flow of solving.",
        },
        {
          "message": "🟡 Medium puzzles need hidden singles and some pencil mark thinking.",
          "detail": "Once you're comfortable with Easy, Medium is the perfect next challenge.",
        },
        {
          "message": "🔴 Hard puzzles require advanced techniques like 'pairs' and 'triples'.",
          "detail": "Don't worry about Hard for now — unlock it by mastering Easy and Medium first!",
        },
      ],
    },
    {
      "title": "You're Ready to Play! 🎉",
      "icon": Icons.emoji_events,
      "steps": [
        {
          "message": "🌟 Congratulations! You've completed all 10 lessons!",
          "detail": "You now know the rules, basic strategies, and how to use the app. You're ready to start solving!",
        },
        {
          "message": "💪 Start with Easy Level 1 and work your way up.",
          "detail": "Don't rush — Sudoku rewards patience. The more you play, the faster and sharper you'll get.",
        },
        {
          "message": "🏅 Earn 3 stars on every level, conquer the Daily Challenge, and become a Sudoku master!",
          "detail": "Good luck — we believe in you. Now go solve your first puzzle! 🎯",
        },
      ],
    },
  ];

  void loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      List<String>? saved = prefs.getStringList("completed_lessons");
      if (saved != null) {
        completedLessons = saved.map(int.parse).toSet();
      }
    });
  }

  void saveCompleted(int lessonIndex) async {
    final prefs = await SharedPreferences.getInstance();
    completedLessons.add(lessonIndex);
    prefs.setStringList(
        "completed_lessons", completedLessons.map((e) => e.toString()).toList());
  }

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  void nextStep() {
    final lesson = lessons[currentLesson];
    final steps = lesson["steps"] as List;

    if (currentStep < steps.length - 1) {
      setState(() => currentStep++);
    } else {
      saveCompleted(currentLesson);
      if (currentLesson < lessons.length - 1) {
        setState(() {
          currentLesson++;
          currentStep = 0;
        });
      } else {
        Navigator.pop(context);
      }
    }
  }

  void prevStep() {
    if (currentStep > 0) {
      setState(() => currentStep--);
    } else if (currentLesson > 0) {
      setState(() {
        currentLesson--;
        final steps = lessons[currentLesson]["steps"] as List;
        currentStep = steps.length - 1;
      });
    }
  }

  void jumpToLesson(int index) {
    setState(() {
      currentLesson = index;
      currentStep = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lesson = lessons[currentLesson];
    final steps = lesson["steps"] as List;
    final step = steps[currentStep];
    final isLastStep = currentStep == steps.length - 1;
    final isLastLesson = currentLesson == lessons.length - 1;

    return Scaffold(
      backgroundColor: Color(0xFFEAF0FF),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Learn Sudoku", style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Column(
        children: [

          // Lesson list strip
          Container(
            color: Colors.blue.shade50,
            height: 64,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              itemCount: lessons.length,
              itemBuilder: (context, i) {
                bool isActive = i == currentLesson;
                bool isDone = completedLessons.contains(i);
                return GestureDetector(
                  onTap: () => jumpToLesson(i),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    margin: EdgeInsets.only(right: 8),
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.blue
                          : isDone
                              ? Colors.green.shade100
                              : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isActive ? Colors.blue : Colors.blue.shade100,
                      ),
                    ),
                    child: Text(
                      "${i + 1}",
                      style: TextStyle(
                        color: isActive
                            ? Colors.white
                            : isDone
                                ? Colors.green.shade700
                                : Colors.blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Main content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Lesson header
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(lesson["icon"] as IconData,
                            color: Colors.blue, size: 26),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Lesson ${currentLesson + 1} of ${lessons.length}",
                              style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                            Text(
  lesson["title"] as String,
  style: TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.blue.shade900,
  ),
),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 24),

                  // Step progress dots
                  Row(
                    children: List.generate(steps.length, (i) {
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        margin: EdgeInsets.only(right: 6),
                        width: i == currentStep ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i <= currentStep
                              ? Colors.blue
                              : Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 20),

Container(
  height: 240,
  margin: EdgeInsets.only(bottom: 20),
  padding: EdgeInsets.all(16),
  decoration: BoxDecoration(
    gradient: LinearGradient(
  colors: [
    Color(0xFFE8F4FF),
    Color(0xFFDDEFFF),
  ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(24),
    boxShadow: [
      BoxShadow(
        color: Colors.blue.withOpacity(0.12),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  ),
  child: LessonVisual(
    lessonIndex: currentLesson,
  ),
),

                  // Guide message bubble
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.blue,
                        child: Text("G",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Color.fromARGB(255, 114, 185, 202),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(16),
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.08),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              )
                            ],
                          ),
                          child: Text(
                            step["message"] as String,
                            style: TextStyle(
                                fontSize: 16, height: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16),

                  // Detail card
                  

                  SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Navigation buttons
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.blue.shade50)),
            ),
            child: Row(
              children: [
                if (currentLesson > 0 || currentStep > 0)
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: prevStep,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.blue),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text("Back",
                          style: TextStyle(color: Colors.blue)),
                    ),
                  ),
                if (currentLesson > 0 || currentStep > 0) SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      isLastStep && isLastLesson
                          ? "🎉 Let's Play!"
                          : isLastStep
                              ? "Next Lesson →"
                              : "Got it! →",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}