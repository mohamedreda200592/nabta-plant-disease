import 'package:flutter/material.dart';
import 'package:nabta_diseas/Screens/HomePage.dart';

void main() {
  runApp(const NabtaApp());
}

class NabtaApp extends StatelessWidget {
  const NabtaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NABTA AI',

      home: PlantDetectionPage(),
    );
  }
}
