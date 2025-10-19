import 'package:mood_support_app/core/services/database_servi%D1%81e.dart';
import '../models/mood_entry.dart';

class MoodRepository {
  final SQLiteDatabaseService databaseService;

  MoodRepository({required this.databaseService});

  Future<int> insert(MoodEntry mood) async {
    final db = await databaseService.database;
    return await db.insert('mood_entries', mood.toMap());
  }

  Future<List<MoodEntry>> getAll() async {
    final db = await databaseService.database;
    final List<Map<String, dynamic>> maps = 
        await db.query('mood_entries', orderBy: 'timestamp DESC');
    
    return maps.map((map) => MoodEntry.fromMap(map)).toList();
  }

  Future<MoodEntry?> getById(int id) async {
    final db = await databaseService.database;
    final List<Map<String, dynamic>> maps = 
        await db.query('mood_entries', where: 'id = ?', whereArgs: [id]);
    
    if (maps.isNotEmpty) {
      return MoodEntry.fromMap(maps.first);
    }
    return null;
  }

  Future<int> update(MoodEntry mood) async {
    if (mood.id == null) {
      return 0; // Нельзя обновить запись без ID
    }
    
    final db = await databaseService.database;
    return await db.update(
      'mood_entries',
      mood.toMap(),
      where: 'id = ?',
      whereArgs: [mood.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await databaseService.database;
    return await db.delete(
      'mood_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}