import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() {
  runApp(const CluedoZApp());
}

class CluedoZApp extends StatelessWidget {
  const CluedoZApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CluedoZ',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
