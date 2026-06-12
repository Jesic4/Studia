import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 
import 'package:frontend/home/home_content.dart';
import 'package:frontend/home/home_page.dart';
import 'package:frontend/profile/profile_page.dart';
import 'package:frontend/screens/splash.dart';
import 'package:frontend/screens/welcome.dart';

final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pixlipljqpuqcexggpyj.supabase.co', 
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBpeGxpcGxqcXB1cWNleGdncHlqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEwOTgxMjMsImV4cCI6MjA5NjY3NDEyM30.K0Q_xZPS2sVAu3c_e-0ALUrbv14g0YnpAPhGKEzZS2w',          
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, 
      title: 'Studia', 
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple), 
      ),
      home: const Splash(), 
    );
  }
}