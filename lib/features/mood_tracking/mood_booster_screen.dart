// features/mood_booster/mood_booster_screen.dart
import 'package:flutter/material.dart';

class MoodBoosterScreen extends StatelessWidget {
  const MoodBoosterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Booster'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            title: 'Positive Quotes',
            icon: Icons.format_quote,
            color: Colors.blue,
            content: Column(
              children: [
                _buildQuoteCard(
                  'The only way to do great work is to love what you do.',
                  '- Steve Jobs',
                ),
                _buildQuoteCard(
                  'You are enough just as you are.',
                  '- Meghan Markle',
                ),
                _buildQuoteCard(
                  'Every day may not be good, but there is something good in every day.',
                  '- Alice Morse Earle',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildSection(
            title: 'Funny Memes',
            icon: Icons.emoji_emotions,
            color: Colors.green,
            content: const Column(
              children: [
                Text(
                  '🦄 When you finally fix a bug after 5 hours',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 10),
                Text(
                  '🐱 Me: I\'ll just code for 30 minutes...\nAlso me: *5 hours later*',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 10),
                Text(
                  '🚀 My code vs. What the client expected',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildSection(
            title: 'Quick Mood Lifters',
            icon: Icons.favorite,
            color: Colors.red,
            content: Column(
              children: [
                _buildActionCard(
                  'Take 3 deep breaths',
                  Icons.self_improvement,
                  () {},
                ),
                _buildActionCard(
                  'Listen to favorite song',
                  Icons.music_note,
                  () {},
                ),
                _buildActionCard(
                  'Dance for 1 minute',
                  Icons.directions_run,
                  () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required Widget content,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteCard(String quote, String author) {
    return Card(
      color: Colors.blue[50],
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              quote,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 4),
            Text(
              author,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(String text, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(text),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}