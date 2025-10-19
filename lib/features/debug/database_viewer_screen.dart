import 'package:flutter/material.dart';
import 'package:mood_support_app/core/services/database_export.dart';
import 'package:mood_support_app/core/services/database_servi%D1%81e.dart';
import 'package:mood_support_app/features/mood_tracking/mood_provider.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/mood_entry.dart';

class DatabaseViewerScreen extends StatelessWidget {
  const DatabaseViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Viewer'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () async {
              final exportService = DatabaseExportService(
                databaseService: SQLiteDatabaseService()
              );
              await exportService.exportDatabaseToDesktop();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Database exported to Desktop!')),
              );
            },
          ),
        ],
      ),
      body: const DatabaseContent(),
    );
  }
}

class DatabaseContent extends StatelessWidget {
  const DatabaseContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MoodProvider>(
      builder: (context, moodProvider, child) {
        if (moodProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final entries = moodProvider.moodEntries;
        
        if (entries.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.data_array, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No data yet'),
                Text('Add some mood entries first!', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return Column(
          children: [
            _buildStatsPanel(entries),
            Expanded(
              child: ListView.builder(
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return _buildMoodEntryCard(entry, context);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsPanel(List<MoodEntry> entries) {
    final averageMood = entries.isEmpty ? 0 : 
        entries.map((e) => e.moodValue).reduce((a, b) => a + b) / entries.length;
    
    final moodDistribution = Map<int, int>();
    for (var entry in entries) {
      moodDistribution[entry.moodValue] = (moodDistribution[entry.moodValue] ?? 0) + 1;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Column(
        children: [
          Text(
            '📊 Statistics: ${entries.length} entries',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Average', averageMood.toStringAsFixed(1)),
              _buildStatItem('Days', _calculateUniqueDays(entries).toString()),
              _buildStatItem('With Notes', entries.where((e) => e.note != null && e.note!.isNotEmpty).length.toString()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  int _calculateUniqueDays(List<MoodEntry> entries) {
    final uniqueDays = entries.map((e) => DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day)).toSet();
    return uniqueDays.length;
  }

  Widget _buildMoodEntryCard(MoodEntry entry, BuildContext context) {
    final moodEmoji = _getMoodEmoji(entry.moodValue);
    
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: ListTile(
        leading: Text(moodEmoji, style: const TextStyle(fontSize: 24)),
        title: Text('Mood: ${entry.moodValue}/5 - ${_formatDateTime(entry.timestamp)}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.note != null && entry.note!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('"${entry.note!}"', style: const TextStyle(fontStyle: FontStyle.italic)),
              ),
            Text('ID: ${entry.id} • ${entry.timestamp.toIso8601String()}'),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _showDeleteDialog(context, entry),
        ),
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

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.day}/${dateTime.month}';
  }

  void _showDeleteDialog(BuildContext context, MoodEntry entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: Text('Delete mood entry from ${_formatDateTime(entry.timestamp)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Добавить метод удаления в MoodProvider
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Entry deleted (feature coming soon)')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}