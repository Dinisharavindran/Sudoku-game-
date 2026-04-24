import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';

class NameScreen extends StatefulWidget {
  final String loginType; // guest / google / manual
  final String? prefilledName; // 🔥 NEW

  const NameScreen({
    super.key,
    required this.loginType,
    this.prefilledName,
  });

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {

  late TextEditingController nameController;

  @override
  void initState() {
    super.initState();

    // 🔥 Prefill name if available
    nameController = TextEditingController(
      text: widget.prefilledName ?? "",
    );
  }

  void saveUser() async {
    String name = nameController.text.trim();

    if (name.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("username", name);
    await prefs.setString("login_type", widget.loginType);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEAF0FF),

      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Icon(Icons.person, size: 70, color: Colors.deepPurple),

              SizedBox(height: 20),

              Text(
                "Almost there 👇",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 10),

              Text(
                "Enter your name to continue",
                style: TextStyle(color: Colors.grey[700]),
              ),

              SizedBox(height: 25),

              TextField(
                controller: nameController,
                onChanged: (_) => setState(() {}), // 🔥 update button state
                decoration: InputDecoration(
                  hintText: "Enter your name",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              SizedBox(height: 25),

              ElevatedButton(
                onPressed: nameController.text.trim().isEmpty
                    ? null
                    : saveUser, // 🔥 disable if empty
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                      horizontal: 40, vertical: 14),
                ),
                child: Text("Continue"),
              )
            ],
          ),
        ),
      ),
    );
  }
}