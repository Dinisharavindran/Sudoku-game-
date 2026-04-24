import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import '../logic/sudoku_generator.dart';

class GameScreen extends StatefulWidget {
  final String difficulty;
  final int level;

  final List<List<int>>? savedBoard;
  final List<List<int>>? savedSolution;
  final int? savedSeconds;
  final int? savedMistakes;
  final int? savedHints;

  GameScreen({
    required this.difficulty,
    required this.level,
    this.savedBoard,
    this.savedSolution,
    this.savedSeconds,
    this.savedMistakes,
    this.savedHints,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<List<int>> board;
  late List<List<int>> solution;
  late List<List<bool>> isOriginal;
  bool isLoading = true;
  final player = AudioPlayer();

  int selectedRow = -1;
  int selectedCol = -1;

  int wrongRow = -1;
  int wrongCol = -1;

  bool noteMode = false;
  int mistakes = 0;
  int hintsLeft = 3;

  int seconds = 0;
  late Timer timer;

  late ConfettiController _confettiController;

  Map<int, int> numberCount = {};

  List<List<Set<int>>> notes = 
      List.generate(9, (_) => List.generate(9, (_) => <int>{}));

  List<List<List<int>>> history = [];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: Duration(seconds: 2));

    loadGame();
    startTimer();
  }

  Future<void> loadGame() async {
    final prefs = await SharedPreferences.getInstance();
    String key = widget.level == 0
        ? "daily_${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}"
        : "${widget.difficulty}_${widget.level}";

    if (widget.level == 0) {
      bool dailyCompleted = prefs.getBool("${key}_completed") ?? false;
      if (dailyCompleted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showDailyChallengeCompletedDialog();
        });
        setState(() {
          isLoading = false;
        });
        return;
      }
    }

    if (prefs.containsKey("${key}_board")) {
      board = (jsonDecode(prefs.getString("${key}_board")!) as List)
          .map((e) => List<int>.from(e))
          .toList();

      solution = (jsonDecode(prefs.getString("${key}_solution")!) as List)
          .map((e) => List<int>.from(e))
          .toList();

      isOriginal = (prefs.containsKey("${key}_original"))
        ? (jsonDecode(prefs.getString("${key}_original")!) as List)
            .map((e) => List<bool>.from(e))
            .toList()
        : List.generate(9, (r) => List.generate(9, (c) => board[r][c] != 0));

      seconds = prefs.getInt("${key}_time") ?? 0;
      mistakes = prefs.getInt("${key}_mistakes") ?? 0;
      hintsLeft = prefs.getInt("${key}_hints") ?? 3;
    } else {
      String difficulty = widget.difficulty;

      if (widget.level > 7) difficulty = "hard";
      else if (widget.level > 4) difficulty = "medium";

      var generator = SudokuGenerator();
      var data = generator.generate(difficulty);

      board = data["puzzle"]!.map((r) => [...r]).toList();
      solution = data["solution"]!;

      isOriginal = List.generate(9, (r) => List.generate(9, (c) => board[r][c] != 0));

      await saveGame();
    }

    initializeCounts();

    setState(() {
      isLoading = false;
    });
  }

  void showDailyChallengeCompletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text("Completed!"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: Colors.orange, size: 48),
            SizedBox(height: 12),
            Text(
              "You've already completed today's Daily Challenge!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              "Come back tomorrow for a new challenge!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text("OK", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> playSound(String file) async {
    try {
      await player.play(AssetSource("sounds/$file"));
    } catch (e) {
      debugPrint("Sound error: $e");
    }
  }

  Future<void> saveGame() async {
    final prefs = await SharedPreferences.getInstance();
    String key = widget.level == 0
        ? "daily_${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}"
        : "${widget.difficulty}_${widget.level}";

    prefs.setString("${key}_board", jsonEncode(board));
    prefs.setString("${key}_solution", jsonEncode(solution));
    prefs.setString("${key}_original", jsonEncode(isOriginal));
    prefs.setInt("${key}_time", seconds);
    prefs.setInt("${key}_mistakes", mistakes);
    prefs.setInt("${key}_hints", hintsLeft);
  }

  void initializeCounts() {
    numberCount = {for (int i = 1; i <= 9; i++) i: 0};

    for (var row in board) {
      for (var num in row) {
        if (num != 0) {
          numberCount[num] = (numberCount[num] ?? 0) + 1;
        }
      }
    }
  }

  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (_) async {
      seconds++;
      await saveGame();
      if (mounted) {
        setState(() {});
      }
    });
  }

  String formatTime() {
    int min = seconds ~/ 60;
    int sec = seconds % 60;
    return "$min:${sec.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    timer.cancel();
    _confettiController.dispose();
    player.dispose();
    super.dispose();
  }

  void saveState() {
    history.add(board.map((row) => [...row]).toList());
  }

  void undo() {
    if (history.isNotEmpty) {
      setState(() {
        board = history.removeLast();
        initializeCounts();
      });
    }
  }

  void erase() {
    if (selectedRow != -1 && selectedCol != -1) {
      if (isOriginal[selectedRow][selectedCol]) return;

      int current = board[selectedRow][selectedCol];

      if (current != 0) {
        numberCount[current] = (numberCount[current] ?? 0) - 1;
      }

      saveState();

      setState(() {
        board[selectedRow][selectedCol] = 0;
        notes[selectedRow][selectedCol].clear();
      });

      saveGame();
    }
  }

  void useHint() {
    if (hintsLeft <= 0) return;

    if (selectedRow != -1 && selectedCol != -1) {
      if (board[selectedRow][selectedCol] == solution[selectedRow][selectedCol]) {
        return;
      }

      int correct = solution[selectedRow][selectedCol];
      int old = board[selectedRow][selectedCol];

      saveState();

      setState(() {
        if (old != 0) {
          numberCount[old] = (numberCount[old] ?? 0) - 1;
        }
        board[selectedRow][selectedCol] = correct;
        numberCount[correct] = (numberCount[correct] ?? 0) + 1;
        notes[selectedRow][selectedCol].clear();
        hintsLeft--;
      });

      saveGame();
      checkWin();
    }
  }

  void fillNumber(int number) async {
    if (selectedRow == -1 || selectedCol == -1) return;

    if (isOriginal[selectedRow][selectedCol]) {
      return;
    }

    await playSound("click.mp3");

    saveState();

    if (noteMode) {
      setState(() {
        if (notes[selectedRow][selectedCol].contains(number)) {
          notes[selectedRow][selectedCol].remove(number);
        } else {
          notes[selectedRow][selectedCol].add(number);
        }
      });
      return;
    }

    if (solution[selectedRow][selectedCol] != number) {
      await playSound("wrong.mp3");

      mistakes++;
      wrongRow = selectedRow;
      wrongCol = selectedCol;

      HapticFeedback.vibrate();

      setState(() {});

      Future.delayed(Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            wrongRow = -1;
            wrongCol = -1;
          });
        }
      });

      if (mistakes >= 3) {
        showGameOver();
        return;
      }

      await saveGame();
      return;
    }

    await playSound("correct.mp3");

    int old = board[selectedRow][selectedCol];

    setState(() {
      if (old != 0) {
        numberCount[old] = (numberCount[old] ?? 0) - 1;
      }

      notes[selectedRow][selectedCol].clear();

      board[selectedRow][selectedCol] = number;
      numberCount[number] = (numberCount[number] ?? 0) + 1;
    });

    await saveGame();
    checkWin();
  }

  void checkWin() {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board[r][c] != solution[r][c]) return;
      }
    }
    nextLevel();
  }

  void showGameOver() {
    timer.cancel();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Text("Too many mistakes! Better luck next time."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text("OK"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              restartGame();
            },
            child: Text("Try Again"),
          ),
        ],
      ),
    );
  }

  void nextLevel() async {
    timer.cancel();

    _confettiController.play();

    if (widget.level == 0) {
      await updateDailyStreak();
      await markDailyCompleted();
    }

    await clearSavedGame();

    int stars;

    if (seconds <= 600) {
      stars = 3;
    } else if (seconds <= 900) {
      stars = 2;
    } else {
      stars = 1;
    }

    if (mistakes > 0) {
      stars = stars - 1;
      if (stars < 1) stars = 1;
    }

    if (widget.level == 0) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            "Daily Challenge Completed!",
            style: TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Time: ${formatTime()}",
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                "Mistakes: $mistakes",
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  return Icon(
                    Icons.star,
                    size: 32,
                    color: i < stars ? Colors.orange : Colors.grey[300],
                  );
                }),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.blue, size: 24),
                    SizedBox(height: 8),
                    Text(
                      "Great job!",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Next daily challenge will be available tomorrow!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(
                      context, {"dailyCompleted": true, "stars": stars});
                },
                child: Text("Done", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            "Level Completed!",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Time: ${formatTime()}",
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                "Mistakes: $mistakes",
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  return Icon(
                    Icons.star,
                    size: 32,
                    color: i < stars ? Colors.orange : Colors.grey[300],
                  );
                }),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(
                    context,
                    {
                      "level": widget.level + 1,
                      "stars": stars,
                    },
                  );
                },
                child: Text("Next", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      );
    }
  }

  Future<void> markDailyCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    String key =
        "daily_${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}";
    await prefs.setBool("${key}_completed", true);
  }

  Future<void> clearSavedGame() async {
    final prefs = await SharedPreferences.getInstance();

    String key = widget.level == 0
        ? "daily_${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}"
        : "${widget.difficulty}_${widget.level}";

    await prefs.remove("${key}_board");
    await prefs.remove("${key}_solution");
    await prefs.remove("${key}_original");
    await prefs.remove("${key}_time");
    await prefs.remove("${key}_mistakes");
    await prefs.remove("${key}_hints");
  }

  Future<void> updateDailyStreak() async {
    final prefs = await SharedPreferences.getInstance();

    DateTime today = DateTime.now();
    String todayStr = "${today.year}-${today.month}-${today.day}";

    String? lastDate = prefs.getString("last_completed_date");

    int currentStreak = prefs.getInt("current_streak") ?? 0;
    int bestStreak = prefs.getInt("best_streak") ?? 0;

    if (lastDate != null) {
      DateTime last = DateTime.parse(lastDate);
      int diff = today.difference(last).inDays;

      if (diff == 1) {
        currentStreak += 1;
      } else if (diff == 0) {
        return;
      } else {
        currentStreak = 1;
      }
    } else {
      currentStreak = 1;
    }

    if (currentStreak > bestStreak) {
      bestStreak = currentStreak;
    }

    await prefs.setString("last_completed_date", todayStr);
    await prefs.setInt("current_streak", currentStreak);
    await prefs.setInt("best_streak", bestStreak);
  }

  void restartGame() async {
    final prefs = await SharedPreferences.getInstance();

    String key = widget.level == 0
        ? "daily_${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}"
        : "${widget.difficulty}_${widget.level}";

    await prefs.remove("${key}_board");
    await prefs.remove("${key}_solution");
    await prefs.remove("${key}_original");
    await prefs.remove("${key}_time");
    await prefs.remove("${key}_mistakes");
    await prefs.remove("${key}_hints");

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          difficulty: widget.difficulty,
          level: widget.level,
        ),
      ),
    );
  }

  void resumeGame() async {
    final prefs = await SharedPreferences.getInstance();

    if (!prefs.containsKey("board")) return;

    List<List<int>> boardData =
        (jsonDecode(prefs.getString("board")!) as List)
            .map((row) => List<int>.from(row))
            .toList();

    List<List<int>> solutionData =
        (jsonDecode(prefs.getString("solution")!) as List)
            .map((row) => List<int>.from(row))
            .toList();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          difficulty: prefs.getString("difficulty")!,
          level: prefs.getInt("level")!,
          savedBoard: boardData,
          savedSolution: solutionData,
          savedSeconds: prefs.getInt("seconds"),
          savedMistakes: prefs.getInt("mistakes"),
          savedHints: prefs.getInt("hints"),
        ),
      ),
    );
  }

  Color getCellBg(int r, int c) {
    if (r == wrongRow && c == wrongCol) return Colors.red.shade300;

    if (r == selectedRow && c == selectedCol) return Colors.blue.shade300;

    if (r == selectedRow || c == selectedCol) return Colors.blue.shade50;

    if (selectedRow != -1 && selectedCol != -1) {
      int boxRowStart = (selectedRow ~/ 3) * 3;
      int boxColStart = (selectedCol ~/ 3) * 3;
      if (r >= boxRowStart &&
          r < boxRowStart + 3 &&
          c >= boxColStart &&
          c < boxColStart + 3) {
        return Colors.blue.shade50;
      }
    }

    if (selectedRow != -1 &&
        selectedCol != -1 &&
        board[r][c] != 0 &&
        board[selectedRow][selectedCol] != 0 &&
        board[selectedRow][selectedCol] == board[r][c]) {
      return Colors.yellow.shade200;
    }

    return Colors.white;
  }

  Widget buildNotes(int r, int c) {
    return GridView.builder(
      physics: NeverScrollableScrollPhysics(),
      itemCount: 9,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
      itemBuilder: (_, i) {
        int num = i + 1;
        return Center(
          child: Text(
            notes[r][c].contains(num) ? "$num" : "",
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
          ),
        );
      },
    );
  }

  Widget buildNumber(int num) {
    bool isFull = (numberCount[num] ?? 0) >= 9;

    return GestureDetector(
      onTap: isFull ? null : () => fillNumber(num),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 150),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isFull ? Colors.grey[400] : Colors.blue,
          boxShadow: isFull
              ? []
              : [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Center(
          child: Text(
            "$num",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildControlButton(IconData icon, String label, VoidCallback onTap,
      {bool isActive = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isActive ? Colors.blue : Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.white : Colors.blue,
              size: 22,
            ),
          ),
          SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Color(0xFFEAF0FF),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.blue),
              SizedBox(height: 16),
              Text(
                "Loading puzzle...",
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFFEAF0FF),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 0,
        title: Text(
          widget.level == 0 ? "Daily Challenge" : "Level ${widget.level}",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () async {
            await saveGame();
            Navigator.pop(context);
          },
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.timer, color: Colors.white, size: 18),
                SizedBox(width: 4),
                Text(
                  formatTime(),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          // Mistakes indicator
                          Container(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Mistakes: ",
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 13,
                                  ),
                                ),
                                ...List.generate(3, (i) {
                                  return Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 2),
                                    child: Icon(
                                      i < mistakes
                                          ? Icons.close
                                          : Icons.circle_outlined,
                                      color: i < mistakes
                                          ? Colors.red
                                          : Colors.grey[400],
                                      size: 18,
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),

                          // Sudoku Grid
                          Expanded(
                            child: Center(
                              child: Container(
                                margin: EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: GridView.builder(
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount: 81,
                                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 9,
                                      ),
                                      itemBuilder: (_, i) {
                                        int r = i ~/ 9;
                                        int c = i % 9;

                                        return GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              selectedRow = r;
                                              selectedCol = c;
                                            });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: getCellBg(r, c),
                                              border: Border(
                                                top: BorderSide(
                                                  width: r % 3 == 0 ? 2 : 0.5,
                                                  color: r % 3 == 0
                                                      ? Colors.black87
                                                      : Colors.grey[400]!,
                                                ),
                                                left: BorderSide(
                                                  width: c % 3 == 0 ? 2 : 0.5,
                                                  color: c % 3 == 0
                                                      ? Colors.black87
                                                      : Colors.grey[400]!,
                                                ),
                                                right: BorderSide(
                                                  width: c == 8 ? 2 : 0,
                                                  color: Colors.black87,
                                                ),
                                                bottom: BorderSide(
                                                  width: r == 8 ? 2 : 0,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ),
                                            child: Center(
                                              child: board[r][c] != 0
                                                  ? Text(
                                                      board[r][c].toString(),
                                                      style: TextStyle(
                                                        fontSize: 20,
                                                        fontWeight: FontWeight.bold,
                                                        color: isOriginal[r][c]
                                                            ? Colors.black
                                                            : Colors.blue[700],
                                                      ),
                                                    )
                                                  : buildNotes(r, c),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: 12),

                          // Number pad
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(9, (i) => buildNumber(i + 1)),
                            ),
                          ),

                          SizedBox(height: 12),

                          // Control buttons
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                buildControlButton(Icons.undo, "Undo", undo),
                                buildControlButton(Icons.delete_outline, "Erase", erase),
                                buildControlButton(
                                  Icons.edit_note,
                                  "Notes",
                                  () => setState(() => noteMode = !noteMode),
                                  isActive: noteMode,
                                ),
                                buildControlButton(
                                  Icons.lightbulb_outline,
                                  "Hint ($hintsLeft)",
                                  useHint,
                                ),
                                buildControlButton(
                                  Icons.refresh,
                                  "Restart",
                                  () {
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: Text("Restart Game?"),
                                        content: Text(
                                            "Are you sure you want to restart? All progress will be lost."),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context),
                                            child: Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                              restartGame();
                                            },
                                            child: Text(
                                              "Restart",
                                              style: TextStyle(color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: [
                  Colors.blue,
                  Colors.green,
                  Colors.orange,
                  Colors.pink,
                  Colors.purple,
                  Colors.yellow,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}