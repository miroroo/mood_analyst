import 'package:flutter/material.dart';
import 'package:mood_support_app/core/services/database_export.dart';
import 'package:mood_support_app/core/services/database_servi%D1%81e.dart';
import 'package:mood_support_app/data/models/mood_entry.dart';
import 'package:mood_support_app/features/mood_tracking/mood_provider.dart';
import 'package:provider/provider.dart';

class DebugPanel extends StatefulWidget {
  const DebugPanel({super.key});

  @override
  State<DebugPanel> createState() => _DebugPanelState();
}

class _DebugPanelState extends State<DebugPanel> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 50,
      right: 10,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: _isExpanded ? 300 : 50,
        height: _isExpanded ? 400 : 50,
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              blurRadius: 10,
              color: Colors.black.withOpacity(0.3),
            ),
          ],
        ),
        child: _isExpanded ? _buildExpandedPanel() : _buildCollapsedPanel(),
      ),
    );
  }

  Widget _buildCollapsedPanel() {
    return InkWell(
      onTap: () => setState(() => _isExpanded = true),
      child: const Icon(Icons.bug_report, color: Colors.white),
    );
  }

  Widget _buildExpandedPanel() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: _buildDebugOptions(),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white24)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bug_report, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          const Text('Debug Panel', style: TextStyle(color: Colors.white)),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 20),
            onPressed: () => setState(() => _isExpanded = false),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugOptions() {
    final moodProvider = context.read<MoodProvider>();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Информация о базе данных
        _buildDebugButton(
          '📊 Database Info',
          () async {
            final exportService = DatabaseExportService(
              databaseService: SQLiteDatabaseService()
            );
            await exportService.printDatabaseInfo();
          },
        ),
        
        // Экспорт БД
        _buildDebugButton(
          '📤 Export Database',
          () async {
            final exportService = DatabaseExportService(
              databaseService: SQLiteDatabaseService()
            );
            final path = await exportService.exportDatabaseToDesktop();
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Exported to: $path'),
                duration: const Duration(seconds: 3),
              ),
            );
          },
        ),
        
        // Добавить тестовые данные
        _buildDebugButton(
          '🧪 Add Test Data',
          () async {
            final testMoods = [
              MoodEntry(moodValue: 5, timestamp: DateTime.now(), note: 'Test - Excellent!'),
              MoodEntry(moodValue: 3, timestamp: DateTime.now().subtract(const Duration(hours: 2)), note: 'Test - Neutral'),
              MoodEntry(moodValue: 1, timestamp: DateTime.now().subtract(const Duration(days: 1)), note: 'Test - Bad day'),
            ];
            
            for (final mood in testMoods) {
              await moodProvider.addMoodEntry(mood);
            }
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Test data added!')),
            );
          },
        ),
        
        // Очистить все данные
        _buildDebugButton(
          '🗑️ Clear All Data',
          () {
            _showClearConfirmationDialog(context, moodProvider);
          },
          color: Colors.red,
        ),
        
        // Перезагрузить данные
        _buildDebugButton(
          '🔄 Reload Data',
          () {
            moodProvider.loadMoodEntries();
          },
        ),
        
        // Информация о приложении
        _buildInfoSection(),
      ],
    );
  }

  Widget _buildDebugButton(String text, VoidCallback onPressed, {Color? color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Colors.blue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(text),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Consumer<MoodProvider>(
        builder: (context, moodProvider, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('App Info', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Mood entries: ${moodProvider.moodEntries.length}', style: const TextStyle(color: Colors.white70)),
              Text('Last update: ${DateTime.now().toString()}', style: const TextStyle(color: Colors.white70)),
            ],
          );
        },
      ),
    );
  }

  void _showClearConfirmationDialog(BuildContext context, MoodProvider moodProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text('This will delete all mood entries. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Здесь добавим очистку данных
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data cleared!')),
              );
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}