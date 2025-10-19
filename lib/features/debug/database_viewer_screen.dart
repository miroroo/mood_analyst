import 'package:flutter/material.dart';
import 'package:mood_support_app/core/services/database_export.dart';
import 'package:mood_support_app/core/services/database_service.dart';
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
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<MoodProvider>().loadMoodEntries();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data refreshed!')),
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
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.data_array, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No data yet'),
                  Text('Add some mood entries first!', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView( // ← ДОБАВЛЕНО: Основная прокрутка
          child: Column(
            children: [
              _buildStatsPanel(entries),
              const SizedBox(height: 8),
              _buildMoodEntriesList(entries, context),
              const SizedBox(height: 16),
            ],
          ),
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

    final mostCommonMood = moodDistribution.entries.isNotEmpty 
        ? moodDistribution.entries.reduce((a, b) => a.value > b.value ? a : b).key 
        : 0;

    return Container(
      width: double.infinity, // ← ИСПРАВЛЕНО: Занимает всю ширину
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Column(
        children: [
          Text(
            '📊 Statistics: ${entries.length} entries',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView( // ← ДОБАВЛЕНО: Горизонтальная прокрутка для статистики
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem('Average', averageMood.toStringAsFixed(1), Icons.assessment),
                const SizedBox(width: 20),
                _buildStatItem('Days', _calculateUniqueDays(entries).toString(), Icons.calendar_today),
                const SizedBox(width: 20),
                _buildStatItem('With Notes', entries.where((e) => e.note != null && e.note!.isNotEmpty).length.toString(), Icons.note),
                const SizedBox(width: 20),
                _buildStatItem('Most Common', '${mostCommonMood}/5', Icons.star),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: Colors.orange),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMoodEntriesList(List<MoodEntry> entries, BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mood History (${entries.length})',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Chip(
                label: Text('Latest first'),
                backgroundColor: Colors.orange[50],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ...entries.reversed.map((entry) => _buildMoodEntryCard(entry, context)).toList(),
      ],
    );
  }

  int _calculateUniqueDays(List<MoodEntry> entries) {
    final uniqueDays = entries.map((e) => DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day)).toSet();
    return uniqueDays.length;
  }

  Widget _buildMoodEntryCard(MoodEntry entry, BuildContext context) {
    final moodEmoji = _getMoodEmoji(entry.moodValue);
    final moodColor = _getMoodColor(entry.moodValue);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: moodColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Center(
            child: Text(moodEmoji, style: const TextStyle(fontSize: 20)),
          ),
        ),
        title: Row(
          children: [
            Text('Mood: ${entry.moodValue}/5', style: TextStyle(fontWeight: FontWeight.bold, color: moodColor)),
            const Spacer(),
            Text(_formatTime(entry.timestamp), style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_formatDate(entry.timestamp), style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            if (entry.note != null && entry.note!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '"${entry.note!}"',
                  style: const TextStyle(fontStyle: FontStyle.italic),
                  maxLines: 2, // ← ДОБАВЛЕНО: Ограничение строк
                  overflow: TextOverflow.ellipsis, // ← ДОБАВЛЕНО: Многоточие при переполнении
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _showDeleteDialog(context, entry),
        ),
        onTap: () => _showEntryDetails(context, entry), // ← ДОБАВЛЕНО: Просмотр деталей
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

  Color _getMoodColor(int moodValue) {
    switch (moodValue) {
      case 1: return Colors.red;
      case 2: return Colors.orange;
      case 3: return Colors.yellow[700]!;
      case 4: return Colors.lightGreen;
      case 5: return Colors.green;
      default: return Colors.grey;
    }
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  void _showDeleteDialog(BuildContext context, MoodEntry entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: Text('Delete mood entry from ${_formatDate(entry.timestamp)} at ${_formatTime(entry.timestamp)}?'),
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

  void _showEntryDetails(BuildContext context, MoodEntry entry) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                _getMoodEmoji(entry.moodValue),
                style: const TextStyle(fontSize: 48),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Mood: ${entry.moodValue}/5',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _getMoodColor(entry.moodValue),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('Date: ${_formatDate(entry.timestamp)}'),
            Text('Time: ${_formatTime(entry.timestamp)}'),
            Text('ID: ${entry.id}'),
            if (entry.note != null && entry.note!.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Note:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(entry.note!),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}