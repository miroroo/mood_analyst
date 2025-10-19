import 'package:flutter/material.dart';
import 'package:mood_support_app/data/models/mood_entry.dart';
import 'package:mood_support_app/data/repositories/mood_repository.dart';

class AppProvider with ChangeNotifier {
  final MoodRepository _moodRepository;
  
  List<MoodEntry> _moodEntries = [];
  bool _isLoading = false;

  AppProvider({required MoodRepository moodRepository}) 
      : _moodRepository = moodRepository;

  List<MoodEntry> get moodEntries => _moodEntries;
  bool get isLoading => _isLoading;

  Future<void> loadMoodEntries() async {
    _isLoading = true;
    notifyListeners();

    try {
      _moodEntries = await _moodRepository.getAll();
    } catch (error) {
      // Обработка ошибок
      print('Error loading mood entries: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMoodEntry(MoodEntry mood) async {
    await _moodRepository.insert(mood);
    await loadMoodEntries(); // Перезагружаем данные
  }
}