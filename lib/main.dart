import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'ide_home.dart';

void main() {
  runApp(const MyIDEApp());
}

class MyIDEApp extends StatelessWidget {
  const MyIDEApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'All Language IDE',
      debugShowCheckedModeBanner: false,
      home: const IDEHomePage(),
    );
  }
}
