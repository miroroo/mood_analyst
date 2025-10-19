import 'package:flutter/material.dart';
import 'package:mood_support_app/features/breathing/breathing_exercise_screen.dart';

import 'package:mood_support_app/features/mood_tracking/mood_provider.dart';
import 'package:mood_support_app/features/mood_tracking/mood_selecter.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/mood_entry.dart';
import '../../../../core/widgets/debug_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          // Добавим кнопку для быстрого просмотра данных
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              // Переход к просмотру данных (добавим позже)
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildMainContent(context),
          // Добавляем отладочную панель (только для разработки)
          if (const bool.fromEnvironment('DEBUG', defaultValue: true)) 
            const DebugPanel(),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context) {
    return Column(
      children: [
        _buildMoodSection(context),
        _buildQuickActions(context),
        _buildRecentMoods(context),
      ],
    );
  }

  Widget _buildMoodSection(BuildContext context) {
    return Consumer<MoodProvider>(
      builder: (context, moodProvider, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'How are you feeling?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              MoodSelector(
                onMoodSelected: (moodValue) {
                  _showAddNoteDialog(context, moodValue, moodProvider);
                },
              ),
            ],
          ),
        );
      },
    );
  }


  void _showAddNoteDialog(BuildContext context, int moodValue, MoodProvider moodProvider) {
    final noteController = TextEditingController();
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Add a note (optional)'),
      content: TextField(
        controller: noteController,
        decoration: const InputDecoration(
          hintText: 'How are you feeling?',
          border: OutlineInputBorder(),
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Закрыть диалог
          },
          child: const Text('Skip'),
        ),
        TextButton(
          onPressed: () async {
            final newEntry = MoodEntry(
              moodValue: moodValue,
              timestamp: DateTime.now(),
              note: noteController.text.isNotEmpty ? noteController.text : null,
            );
            
            try {
              await moodProvider.addMoodEntry(newEntry);
              Navigator.of(context).pop(); // Закрыть диалог после сохранения
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Mood recorded: $moodValue'),
                  duration: const Duration(seconds: 2),
                ),
              );
            } catch (e) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error saving mood: $e'),
                  duration: const Duration(seconds: 3),
                ),
              );
            }
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
  }

Widget _buildQuickActions(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  // Навигация к дыхательным упражнениям
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BreathingExerciseScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.self_improvement),
                label: const Text('Breathing Exercise'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // ... остальной код для View Data
      ],
    ),
  );
}

  Widget _buildRecentMoods(BuildContext context) {
    return Expanded(
      child: Consumer<MoodProvider>(
        builder: (context, moodProvider, child) {
          if (moodProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final recentMoods = moodProvider.moodEntries.take(5).toList();
          
          if (recentMoods.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sentiment_neutral, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No mood entries yet'),
                  Text('Tap on a mood to get started!', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Recent Moods',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: recentMoods.length,
                  itemBuilder: (context, index) {
                    final entry = recentMoods[index];
                    return _buildMoodListItem(entry);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMoodListItem(MoodEntry entry) {
    final moodEmoji = _getMoodEmoji(entry.moodValue);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Text(moodEmoji, style: const TextStyle(fontSize: 24)),
        title: Text('Mood: ${entry.moodValue}/5'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Time: ${_formatTime(entry.timestamp)}'),
            if (entry.note != null && entry.note!.isNotEmpty)
              Text('Note: ${entry.note!}'),
          ],
        ),
        trailing: Text(_formatDate(entry.timestamp)),
      ),
    );
  }

  String _getMoodEmoji(int moodValue) {
    switch (moodValue) {
      case 1: return '😢';
      case 2: return '😞';
      case 3: return '😐';
      case 4: return '😊';
      case 5: return '😄';
      default: return '❓';
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime time) {
    return '${time.day}/${time.month}';
  }
}