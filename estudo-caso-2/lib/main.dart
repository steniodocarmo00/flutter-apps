import 'package:flutter/material.dart';
import 'screens/capture_screen.dart';

void main() {
  runApp(const DetectorBordasApp());
}

class DetectorBordasApp extends StatelessWidget {
  const DetectorBordasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Detector de Bordas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4B0082),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    CaptureScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return const CaptureScreen();
  }
}
