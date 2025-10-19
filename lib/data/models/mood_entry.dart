import 'dart:convert';
import 'package:flutter/foundation.dart';

@immutable
class MoodEntry {
  final int? id;
  final int moodValue; // 1-5 scale
  final String? note;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  const MoodEntry({
    this.id,
    required this.moodValue,
    this.note,
    required this.timestamp,
    this.metadata,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood_value': moodValue,
      'note': note,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'metadata': metadata != null ? jsonEncode(metadata) : null,
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'],
      moodValue: map['mood_value'],
      note: map['note'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      metadata: map['metadata'] != null ? jsonDecode(map['metadata']) : null,
    );
  }

  MoodEntry copyWith({
    int? id,
    int? moodValue,
    String? note,
    DateTime? timestamp,
    Map<String, dynamic>? metadata,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      moodValue: moodValue ?? this.moodValue,
      note: note ?? this.note,
      timestamp: timestamp ?? this.timestamp,
      metadata: metadata ?? this.metadata,
    );
  }
}