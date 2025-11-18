import 'package:flutter/material.dart';
import 'screens/workout_list_screen.dart';

void main() {
  runApp(const IntervalFitApp());
}

class IntervalFitApp extends StatelessWidget {
  const IntervalFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IntervalFit',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const WorkoutListScreen(), // Go back to direct navigation
      debugShowCheckedModeBanner: false,
    );
  }
}
