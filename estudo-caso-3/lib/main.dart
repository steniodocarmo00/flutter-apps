import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/workout_config.dart';
import 'screens/home_screen.dart';
import 'screens/workout_config_screen.dart';
import 'screens/squat_workout_screen.dart';
import 'screens/pushup_workout_screen.dart';
import 'screens/workout_summary_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SquatCounterApp());
}

class SquatCounterApp extends StatelessWidget {
  const SquatCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Squat Counter',
      debugShowCheckedModeBanner: false,
      theme: _buildDarkTheme(),
      initialRoute: '/',
      onGenerateRoute: _generateRoute,
    );
  }

  ThemeData _buildDarkTheme() {
    const primaryColor = Color(0xFF6C63FF);
    const backgroundColor = Color(0xFF0D0D1A);
    const surfaceColor = Color(0xFF1A1A2E);
    const cardColor = Color(0xFF16213E);

    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: Color(0xFFFF6B6B),
        surface: surfaceColor,
        error: Color(0xFFFF5252),
      ),
      cardColor: cardColor,
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: Colors.white70,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: Colors.white60,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: Colors.white38,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        );

      case '/config':
        final mode = settings.arguments as WorkoutMode;
        return MaterialPageRoute(
          builder: (_) => WorkoutConfigScreen(mode: mode),
        );

      case '/workout':
        final config = settings.arguments as WorkoutConfig;
        return MaterialPageRoute(
          builder: (_) => config.mode == WorkoutMode.squat
              ? SquatWorkoutScreen(config: config)
              : PushupWorkoutScreen(config: config),
        );

      case '/summary':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => WorkoutSummaryScreen(
            config: args['config'] as WorkoutConfig,
            totalReps: args['totalReps'] as int,
            completedSets: args['completedSets'] as int,
            totalDuration: args['totalDuration'] as Duration,
            setDurations: args['setDurations'] as List<Duration>,
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Página não encontrada'),
            ),
          ),
        );
    }
  }
}
