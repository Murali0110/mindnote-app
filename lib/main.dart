import 'package:flutter/material.dart';

void main() {
  runApp(MindnoteApp());
}

class MindnoteApp extends StatelessWidget {
  const MindnoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mindnote',
      theme: ThemeData(
        primaryColor: Color(0xFF7FA58B),
        scaffoldBackgroundColor: Color(0xFFFAF6EC),
        fontFamily: 'Roboto',
      ),
      home: OnboardingPage(),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Mindnote',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Your mind, in notes',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF7FA58B),
                padding: EdgeInsets.symmetric(horizontal: 60, vertical: 15),
              ),
              child: Text('Get Started', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
