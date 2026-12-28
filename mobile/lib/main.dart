/*
PeerHour: students find and reserve study slots offered by other students.
CSCI 410 Project 2.
*/
import 'package:flutter/material.dart';
import 'colors.dart';
import 'reminders.dart';
import 'start.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // needed before using a plugin in main
  await setupReminders();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PeerHour',
      theme: ThemeData(
        fontFamily: 'Schibsted Grotesk',
        colorScheme: ColorScheme.fromSeed(seedColor: studentColor, primary: studentColor, surface: Colors.white),
        scaffoldBackgroundColor: paper,
        appBarTheme: const AppBarTheme(foregroundColor: Colors.white),
      ),
      home: const Start(),
    );
  }
}
