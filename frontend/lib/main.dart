import 'package:flutter/material.dart';
import 'package:frontend/home/home_content.dart';
import 'package:frontend/home/home_page.dart';
import 'package:frontend/profile/profile_page.dart';
import 'package:frontend/screens/splash.dart';
import 'package:frontend/screens/welcome.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, 
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple), 
      ),
      home: const HomePage(),
    );
  }
}