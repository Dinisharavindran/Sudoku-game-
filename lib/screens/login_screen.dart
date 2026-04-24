import 'package:flutter/material.dart';
import 'name_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController nameController = TextEditingController();

  void continueWithName() {
    String name = nameController.text.trim();
    if (name.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NameScreen(
          loginType: "manual",
          prefilledName: name,
        ),
      ),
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
              Icon(Icons.grid_4x4, size: 80, color: Colors.deepPurple),
              SizedBox(height: 20),
              Text(
                "Welcome to Sudoku 👋",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Enter your name to start playing",
                style: TextStyle(color: Colors.grey[700]),
              ),
              SizedBox(height: 30),

              // 🔹 NAME INPUT — changed hint text
              TextField(
                controller: nameController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Your name",  // ✅ Changed from "Enter your name"
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              SizedBox(height: 25),
              ElevatedButton(
                onPressed: nameController.text.trim().isEmpty
                    ? null
                    : continueWithName,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                ),
                child: Text("Continue"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
