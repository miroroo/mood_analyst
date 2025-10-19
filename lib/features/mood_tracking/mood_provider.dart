import 'package:flutter/foundation.dart';
import '../../../../data/models/mood_entry.dart';
import '../../../../data/repositories/mood_repository.dart';

class MoodProvider with ChangeNotifier {
  final MoodRepository _moodRepository;
  
  List<MoodEntry> _moodEntries = [];
  bool _isLoading = false;

  MoodProvider({required MoodRepository moodRepository}) 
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
      if (kDebugMode) {
        print('Error loading mood entries: $error');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMoodEntry(MoodEntry mood) async {
  try {
    print('🔄 Adding mood entry: ${mood.moodValue}');
    await _moodRepository.insert(mood);
    print('✅ Mood entry added successfully');
    await loadMoodEntries(); // Перезагружаем данные
    print('📊 Total entries now: ${_moodEntries.length}');
  } catch (error) {
    print('❌ Error adding mood entry: $error');
    rethrow;
  }
}

  Future<void> deleteMoodEntry(int id) async {
  try {
    await _moodRepository.delete(id);
    await loadMoodEntries(); // Перезагружаем данные
  } catch (error) {
    if (kDebugMode) {
      print('Error deleting mood entry: $error');
    }
  }
  }
}