import 'package:flutter/material.dart';
import 'package:mood_support_app/core/services/database_servi%D1%81e.dart';
import 'package:mood_support_app/features/mood_tracking/home_screen.dart';
import 'package:mood_support_app/features/mood_tracking/mood_provider.dart';
import 'package:provider/provider.dart';

import 'core/styles/app_theme.dart';

import 'data/repositories/mood_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  final databaseService = SQLiteDatabaseService();
  final moodRepository = MoodRepository(databaseService: databaseService);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => MoodProvider(moodRepository: moodRepository),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mood Companion',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}