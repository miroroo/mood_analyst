import 'package:flutter/material.dart';
import 'package:mood_support_app/data/models/mood_entry.dart';
import 'package:provider/provider.dart';
import 'package:mood_support_app/features/mood_tracking/mood_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Consumer<MoodProvider>(
        builder: (context, moodProvider, child) {
          final entries = moodProvider.moodEntries;
          
          if (entries.isEmpty) {
            return _buildEmptyAnalytics();
          }
          
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 120,
                flexibleSpace: const FlexibleSpaceBar(
                  title: Text('Mood Analytics', style: TextStyle(color: Colors.white)),
                  background: _GradientBackground(),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  _buildWeeklyChart(entries),
                  _buildMoodDistribution(entries),
                  _buildStatistics(entries),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWeeklyChart(List<MoodEntry> entries) {
    final weekData = _getWeeklyData(entries);
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 15,
            color: Colors.black.withOpacity(0.1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Mood Trend',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: weekData.map((data) {
                // ИСПРАВЛЕНИЕ: Безопасное преобразование в double
                final moodValue = (data['averageMood'] as num).toDouble();
                return Container(
                  width: 60,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        moodValue.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: moodValue * 30,
                        width: 30,
                        decoration: BoxDecoration(
                          color: _getMoodColor(moodValue.round()),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data['day'] as String,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Остальной код без изменений...
  Widget _buildMoodDistribution(List<MoodEntry> entries) {
    final distribution = _getMoodDistribution(entries);
    final total = entries.length;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 15,
            color: Colors.black.withOpacity(0.1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mood Distribution',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Column(
            children: distribution.map((data) {
              final mood = data['mood'] as int;
              final count = data['count'] as int;
              final percentage = total > 0 ? (count / total * 100) : 0;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Text(
                      _getMoodEmoji(mood),
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mood $mood/5',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: _getMoodColor(mood),
                            ),
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: total > 0 ? count / total : 0,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(_getMoodColor(mood)),
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(List<MoodEntry> entries) {
    final stats = _calculateStatistics(entries);
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 15,
            color: Colors.black.withOpacity(0.1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Statistics',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
            itemCount: stats.length,
            itemBuilder: (context, index) {
              final stat = stats[index];
              return _buildStatCard(stat);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(Map<String, dynamic> stat) {
    return Container(
      decoration: BoxDecoration(
        color: (stat['color'] as Color).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: (stat['color'] as Color).withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(stat['icon'] as IconData, color: stat['color'] as Color, size: 24),
          const SizedBox(height: 8),
          Text(
            stat['value'] as String,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: stat['color'] as Color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stat['label'] as String,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyAnalytics() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No data yet',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            'Add some mood entries to see analytics',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getWeeklyData(List<MoodEntry> entries) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 6));
    
    final weekEntries = entries.where((entry) => 
      entry.timestamp.isAfter(weekAgo)).toList();
    
    final Map<String, List<MoodEntry>> dailyEntries = {};
    
    for (var i = 0; i < 7; i++) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final dayKey = '${day.day}/${day.month}';
      dailyEntries[dayKey] = weekEntries.where((entry) => 
        entry.timestamp.day == day.day && 
        entry.timestamp.month == day.month
      ).toList();
    }
    
    return dailyEntries.entries.map((entry) {
      // ИСПРАВЛЕНИЕ: Гарантируем double тип
      final averageMood = entry.value.isEmpty ? 0.0 : 
          entry.value.map((e) => e.moodValue).reduce((a, b) => a + b) / entry.value.length;
      
      return {
        'day': entry.key,
        'averageMood': averageMood, // Теперь всегда double
      };
    }).toList();
  }

  List<Map<String, dynamic>> _getMoodDistribution(List<MoodEntry> entries) {
    final distribution = <int, int>{};
    
    for (var entry in entries) {
      distribution[entry.moodValue] = (distribution[entry.moodValue] ?? 0) + 1;
    }
    
    return distribution.entries.map((entry) => {
      'mood': entry.key,
      'count': entry.value,
    }).toList();
  }

  List<Map<String, dynamic>> _calculateStatistics(List<MoodEntry> entries) {
    final averageMood = entries.isEmpty ? 0 : 
        entries.map((e) => e.moodValue).reduce((a, b) => a + b) / entries.length;
    
    final entriesWithNotes = entries.where((e) => e.note?.isNotEmpty == true).length;
    
    final uniqueDays = entries.map((e) => 
      DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day)
    ).toSet().length;
    
    final currentStreak = _calculateCurrentStreak(entries);
    
    return [
      {
        'icon': Icons.emoji_emotions,
        'label': 'Average Mood',
        'value': averageMood.toStringAsFixed(1),
        'color': Colors.blue,
      },
      {
        'icon': Icons.note,
        'label': 'Entries with Notes',
        'value': '$entriesWithNotes/${entries.length}',
        'color': Colors.green,
      },
      {
        'icon': Icons.calendar_today,
        'label': 'Days Tracked',
        'value': uniqueDays.toString(),
        'color': Colors.orange,
      },
      {
        'icon': Icons.local_fire_department,
        'label': 'Current Streak',
        'value': '$currentStreak days',
        'color': Colors.red,
      },
    ];
  }

  int _calculateCurrentStreak(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;
    
    final sortedEntries = entries..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    var streak = 0;
    var currentDate = DateTime.now();
    
    for (var entry in sortedEntries) {
      final entryDate = DateTime(entry.timestamp.year, entry.timestamp.month, entry.timestamp.day);
      final expectedDate = DateTime(currentDate.year, currentDate.month, currentDate.day);
      
      if (entryDate == expectedDate) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else if (entryDate.isBefore(expectedDate)) {
        break;
      }
    }
    
    return streak;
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
}

class _GradientBackground extends StatelessWidget {
  const _GradientBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade600, Colors.blue.shade600],
        ),
      ),
    );
  }
}