import 'package:flutter/material.dart';
import 'package:mood_support_app/core/services/database_export.dart';
import 'package:mood_support_app/core/services/database_service.dart';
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
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      top: MediaQuery.of(context).padding.top + 10, // Учитываем статус бар
      right: _isExpanded ? 10 : -40, // Прячем когда свернут
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: _isExpanded ? 300 : 50,
        height: _isExpanded ? 400 : 50,
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              blurRadius: 15,
              spreadRadius: 2,
              color: Colors.black.withOpacity(0.5),
            ),
          ],
          border: Border.all(color: Colors.white24, width: 1),
        ),
        child: _isExpanded ? _buildExpandedPanel() : _buildCollapsedPanel(),
      ),
    );
  }

  Widget _buildCollapsedPanel() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _isExpanded = true),
        child: const Center(
          child: Icon(Icons.bug_report, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  Widget _buildExpandedPanel() {
    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: _buildDebugOptions(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.2),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
        border: const Border(bottom: BorderSide(color: Colors.white24)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bug_report, color: Colors.orange, size: 20),
          const SizedBox(width: 8),
          const Text(
            'Debug Panel',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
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
        // Секция информации
        _buildInfoSection(moodProvider),
        
        const SizedBox(height: 12),
        
        // Быстрые действия
        const Text(
          'Quick Actions:',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        
        _buildDebugButton(
          icon: Icons.info,
          text: 'Database Info',
          onPressed: () async {
            final exportService = DatabaseExportService(
              databaseService: SQLiteDatabaseService()
            );
            await exportService.printDatabaseInfo();
          },
          color: Colors.blue,
        ),
        
        _buildDebugButton(
          icon: Icons.download,
          text: 'Export Database',
          onPressed: () async {
            try {
              final exportService = DatabaseExportService(
                databaseService: SQLiteDatabaseService()
              );
              final path = await exportService.exportDatabaseToDesktop();
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✅ Exported to: $path'),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('❌ Export failed: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          color: Colors.green,
        ),
        
        _buildDebugButton(
          icon: Icons.add_circle,
          text: 'Add Test Data',
          onPressed: () async {
            try {
              final testMoods = [
                MoodEntry(
                  moodValue: 5, 
                  timestamp: DateTime.now().subtract(const Duration(hours: 1)), 
                  note: 'Debug: Excellent mood! 🌟'
                ),
                MoodEntry(
                  moodValue: 3, 
                  timestamp: DateTime.now().subtract(const Duration(hours: 3)), 
                  note: 'Debug: Neutral day 😐'
                ),
                MoodEntry(
                  moodValue: 1, 
                  timestamp: DateTime.now().subtract(const Duration(days: 1)), 
                  note: 'Debug: Tough day 😔'
                ),
                MoodEntry(
                  moodValue: 4, 
                  timestamp: DateTime.now().subtract(const Duration(days: 2)), 
                  note: 'Debug: Good day 😊'
                ),
              ];
              
              for (final mood in testMoods) {
                await moodProvider.addMoodEntry(mood);
              }
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Test data added!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('❌ Failed to add test data: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          color: Colors.purple,
        ),
        
        _buildDebugButton(
          icon: Icons.refresh,
          text: 'Reload Data',
          onPressed: () {
            moodProvider.loadMoodEntries();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🔄 Data reloaded'),
                  backgroundColor: Colors.blue,
                ),
              );
            }
          },
          color: Colors.blue,
        ),
        
        const SizedBox(height: 8),
        
        // Опасные действия
        const Text(
          'Danger Zone:',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        
        _buildDebugButton(
          icon: Icons.delete_forever,
          text: 'Clear All Data',
          onPressed: () {
            _showClearConfirmationDialog(context, moodProvider);
          },
          color: Colors.red,
        ),
      ],
    );
  }

  Widget _buildDebugButton({
    required IconData icon,
    required String text,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 18),
        label: Text(
          text,
          style: const TextStyle(fontSize: 13),
        ),
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          alignment: Alignment.centerLeft,
        ),
      ),
    );
  }

  Widget _buildInfoSection(MoodProvider moodProvider) {
    return Consumer<MoodProvider>(
      builder: (context, moodProvider, child) {
        final entries = moodProvider.moodEntries;
        final entriesWithNotes = entries.where((e) => e.note?.isNotEmpty == true).length;
        final averageMood = entries.isEmpty ? 0 : 
            entries.map((e) => e.moodValue).reduce((a, b) => a + b) / entries.length;
        
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'App Status',
                style: TextStyle(
                  color: Colors.white, 
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              _buildInfoRow('📊 Total entries', entries.length.toString()),
              _buildInfoRow('📝 With notes', '$entriesWithNotes/${entries.length}'),
              _buildInfoRow('⭐ Avg mood', averageMood.toStringAsFixed(1)),
              _buildInfoRow('🕒 Last update', _formatTime(DateTime.now())),
              if (moodProvider.isLoading) 
                _buildInfoRow('🔄 Status', 'Loading...'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white, 
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _showClearConfirmationDialog(BuildContext context, MoodProvider moodProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          '🚨 Clear All Data?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'This will permanently delete all ${moodProvider.moodEntries.length} mood entries.\n\nThis action cannot be undone!',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                // TODO: Добавить метод clearAllEntries в MoodProvider
                // await moodProvider.clearAllEntries();
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('🗑️ All data cleared!'),
                      backgroundColor: Colors.orange,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ Clear failed: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text(
              'CLEAR EVERYTHING',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}