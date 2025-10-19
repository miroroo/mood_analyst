import 'package:flutter/material.dart';

class MoodSelector extends StatelessWidget {
  final Function(int) onMoodSelected;

  const MoodSelector({super.key, required this.onMoodSelected});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildMoodButton(1, '😢'),
        _buildMoodButton(2, '😞'),
        _buildMoodButton(3, '😐'),
        _buildMoodButton(4, '😊'),
        _buildMoodButton(5, '😄'),
      ],
    );
  }

  Widget _buildMoodButton(int value, String emoji) {
    return IconButton(
      icon: Text(emoji, style: const TextStyle(fontSize: 30)),
      onPressed: () => onMoodSelected(value),
    );
  }
}