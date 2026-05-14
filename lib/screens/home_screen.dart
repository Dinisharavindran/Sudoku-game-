import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_screen.dart';
import 'profile_screen.dart';
import 'learn_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  String selectedDifficulty = "easy";
  String username = "Player";

  Map<String, int> unlockedLevel = {
    "easy": 1,
    "medium": 1,
    "hard": 1,
  };

  Map<String, Map<int, int>> stars = {
    "easy": {},
    "medium": {},
    "hard": {},
  };

  @override
  void initState() {
    super.initState();
    loadProgress();
    loadUser();
  }

  void loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString("username") ?? "Player";
    });
  }

  void openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen()),
    );
    loadUser();
  }

  void openLearn() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LearnScreen()),
    );
  }

  void openDailyChallenge() async {
    final prefs = await SharedPreferences.getInstance();

    int today = DateTime.now().day;
    int savedDay = prefs.getInt("daily_day") ?? -1;

    if (savedDay != today) {
      await prefs.setInt("daily_day", today);

      await prefs.remove("daily_board");
      await prefs.remove("daily_solution");
      await prefs.remove("daily_time");
      await prefs.remove("daily_mistakes");
      await prefs.remove("daily_hints");
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          difficulty: "medium",
          level: 0,
        ),
      ),
    );
  }

  void saveProgress() async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setInt("easy_unlock", unlockedLevel["easy"]!);
    prefs.setInt("medium_unlock", unlockedLevel["medium"]!);
    prefs.setInt("hard_unlock", unlockedLevel["hard"]!);

    stars.forEach((difficulty, levelMap) {
      levelMap.forEach((level, star) {
        prefs.setInt("${difficulty}_star_$level", star);
      });
    });
  }

  void loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      unlockedLevel["easy"] = prefs.getInt("easy_unlock") ?? 1;
      unlockedLevel["medium"] = prefs.getInt("medium_unlock") ?? 1;
      unlockedLevel["hard"] = prefs.getInt("hard_unlock") ?? 1;

      for (int i = 1; i <= 10; i++) {
        stars["easy"]![i] = prefs.getInt("easy_star_$i") ?? 0;
        stars["medium"]![i] = prefs.getInt("medium_star_$i") ?? 0;
        stars["hard"]![i] = prefs.getInt("hard_star_$i") ?? 0;
      }
    });
  }

  void openGame(int level) async {
    var result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          difficulty: selectedDifficulty,
          level: level,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        unlockedLevel[selectedDifficulty] =
            result["level"] > unlockedLevel[selectedDifficulty]!
                ? result["level"]
                : unlockedLevel[selectedDifficulty]!;

        stars[selectedDifficulty]![level] = result["stars"];
      });

      saveProgress();
    }
  }

  @override
  Widget build(BuildContext context) {

    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Color(0xFFEAF0FF),

      body: SafeArea(
        child: Column(
          children: [

            // HEADER
            Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      "Hi, $username!",
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.blue.shade900,
      ),
    ),

    SizedBox(height: 4),

    Text(
      "Ready to play Sudoku?",
      style: TextStyle(
        fontSize: 14,
        color: Colors.blue.shade600,
        fontWeight: FontWeight.w500,
      ),
    ),
  ],
),
                  GestureDetector(
                    onTap: openProfile,
                    child: CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                  )
                ],
              ),
            ),

            // DAILY CARD
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue, Colors.blueAccent],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Daily Challenge",
                            style: TextStyle(color: Colors.white)),
                        SizedBox(height: 8),
                        Text(
                          "Same puzzle for today",
                          style: TextStyle(color: Colors.white70),
                        ),

                        SizedBox(height: 10),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white),
                          onPressed: openDailyChallenge,
                          child: Text("Play",
                              style: TextStyle(color: Colors.blue)),
                        )
                      ],
                    ),

                    Icon(Icons.star,
                        color: Colors.white, size: 50)
                  ],
                ),
              ),
            ),

            SizedBox(height: 10),

            // LEARN BANNER
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: openLearn,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.school, color: Colors.blue, size: 20),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("New to Sudoku?",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14)),
                            Text("Learn with 10 guided lessons",
                                style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios,
                          size: 14, color: Colors.blue),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 10),

            // DIFFICULTY CHIPS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ["easy", "medium", "hard"].map((d) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: ChoiceChip(
                    label: Text(d.toUpperCase()),
                    selected: selectedDifficulty == d,
                    selectedColor: Colors.blue,
                    onSelected: (_) {
                      setState(() {
                        selectedDifficulty = d;
                      });
                    },
                  ),
                );
              }).toList(),
            ),

            SizedBox(height: 10),

            // LEVEL PATH
            Expanded(
              child: SingleChildScrollView(
                child: SizedBox(
                  height: 1000,
                  child: Stack(
                    children: [

                      CustomPaint(
                        size: Size(double.infinity, double.infinity),
                        painter: PathPainter(width),
                      ),

                      ...List.generate(10, (i) {

                        int level = i + 1;

                        bool unlocked =
                            level <= unlockedLevel[selectedDifficulty]!;

                        double top = i * 90 + 60;

                        double left = (i % 2 == 0)
                            ? width * 0.2
                            : width * 0.6;

                        return Positioned(
                          top: top,
                          left: left,
                          child: GestureDetector(
                            onTap: unlocked ? () => openGame(level) : null,
                            child: Column(
                              children: [

                                Container(
                                  width: 65,
                                  height: 65,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: unlocked
                                        ? Colors.blue
                                        : Colors.grey,
                                  ),
                                  child: Center(
                                    child: unlocked
                                        ? Text("$level",
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18))
                                        : Icon(Icons.lock,
                                            color: Colors.white),
                                  ),
                                ),

                                SizedBox(height: 5),

                                Row(
                                  children: List.generate(3, (index) {

                                    int earned =
                                        stars[selectedDifficulty]?[level] ?? 0;

                                    return Icon(
                                      Icons.star,
                                      size: 14,
                                      color: index < earned
                                          ? Colors.orange
                                          : Colors.grey,
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class PathPainter extends CustomPainter {

  final double width;

  PathPainter(this.width);

  @override
  void paint(Canvas canvas, Size size) {

    Paint paint = Paint()
      ..color = Colors.blue.withOpacity(0.3)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    Path path = Path();

    path.moveTo(width * 0.25, 80);

    for (int i = 1; i < 10; i++) {
      double x = (i % 2 == 0)
          ? width * 0.25
          : width * 0.65;

      double y = i * 90 + 80;

      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}