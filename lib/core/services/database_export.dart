import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:mood_support_app/core/services/database_servi%D1%81e.dart';

class DatabaseExportService {
  final SQLiteDatabaseService databaseService;

  DatabaseExportService({required this.databaseService});

  Future<String> exportDatabaseToDesktop() async {
    try {
      final db_ = await databaseService.database;
      final databasesPath = await getDatabasesPath();
      final dbPath = join(databasesPath, 'mood_companion.db');
      
      // Создаем папку для экспорта
      final desktopPath = join(
        Platform.environment['USERPROFILE']!, 
        'Desktop', 
        'mood_app_exports'
      );
      
      final exportDir = Directory(desktopPath);
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      
      // Имя файла с timestamp
      final timestamp = DateTime.now().toString().replaceAll(RegExp(r'[:\-\.]'), '_');
      final exportPath = join(desktopPath, 'mood_data_$timestamp.db');
      
      // Копируем файл
      await File(dbPath).copy(exportPath);
      
      print('✅ Database exported to: $exportPath');
      return exportPath;
      
    } catch (e) {
      print('❌ Export failed: $e');
      rethrow;
    }
  }

  Future<void> printDatabaseInfo() async {
    try {
      final db = await databaseService.database;
      
      // Информация о таблицах
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
      );
      
      print('📊 === DATABASE INFO ===');
      print('Tables found: ${tables.length}');
      
      for (var table in tables) {
        final tableName = table['name'] as String;
        print('\n📋 Table: $tableName');
        
        // Структура таблицы
        final schema = await db.rawQuery("PRAGMA table_info($tableName)");
        print('   Columns:');
        for (var column in schema) {
          print('     - ${column['name']} (${column['type']})');
        }
        
        // Количество записей
        final count = await db.rawQuery("SELECT COUNT(*) as count FROM $tableName");
        final recordCount = count.first['count'] as int;
        print('   Records: $recordCount');
        
        // Показываем первые 3 записи
        if (recordCount > 0) {
          final sampleData = await db.query(tableName, limit: 3);
          print('   Sample data:');
          for (var row in sampleData) {
            print('     - $row');
          }
        }
      }
      
      print('\n📈 === MOOD STATISTICS ===');
      
      // Статистика настроений
      final moodStats = await db.rawQuery('''
        SELECT 
          COUNT(*) as total_entries,
          AVG(mood_value) as average_mood,
          MIN(mood_value) as min_mood,
          MAX(mood_value) as max_mood,
          COUNT(DISTINCT DATE(timestamp/1000, 'unixepoch')) as unique_days
        FROM mood_entries
      ''');
      
      if (moodStats.isNotEmpty) {
        final stats = moodStats.first;
        print('   Total entries: ${stats['total_entries']}');
        print('   Average mood: ${(stats['average_mood'] as double?)?.toStringAsFixed(2) ?? "N/A"}');
        print('   Min mood: ${stats['min_mood']}');
        print('   Max mood: ${stats['max_mood']}');
        print('   Days tracked: ${stats['unique_days']}');
      }
      
    } catch (e) {
      print('❌ Database info error: $e');
    }
  }

  Future<void> exportToCsv() async {
    try {
      final db = await databaseService.database;
      final entries = await db.query('mood_entries', orderBy: 'timestamp DESC');
      
      final csvData = StringBuffer();
      // Заголовок CSV
      csvData.writeln('id,mood_value,note,timestamp,date_time');
      
      // Данные
      for (var entry in entries) {
        final date = DateTime.fromMillisecondsSinceEpoch(entry['timestamp'] as int);
        csvData.writeln('${entry['id']},${entry['mood_value']},"${entry['note'] ?? ""}",${entry['timestamp']},"${date.toIso8601String()}"');
      }
      
      // Сохраняем CSV
      final desktopPath = join(
        Platform.environment['USERPROFILE']!, 
        'Desktop', 
        'mood_app_exports'
      );
      
      final exportDir = Directory(desktopPath);
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      
      final timestamp = DateTime.now().toString().replaceAll(RegExp(r'[:\-\.]'), '_');
      final csvPath = join(desktopPath, 'mood_data_$timestamp.csv');
      
      await File(csvPath).writeAsString(csvData.toString());
      print('✅ CSV exported to: $csvPath');
      
    } catch (e) {
      print('❌ CSV export failed: $e');
    }
  }
}