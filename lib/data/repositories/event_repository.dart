import '../../models/event_model.dart';
import '../database/database_helper.dart';

class EventRepository {
  final DatabaseHelper _dbHelper;

  EventRepository({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper();

  Future<int> insertEvent(EventModel event) async {
    final db = await _dbHelper.database;
    return await db.insert('events', event.toMap());
  }

  Future<List<EventModel>> getAllEvents() async {
    final db = await _dbHelper.database;
    final maps = await db.query('events', orderBy: 'solar_date ASC');
    return maps.map((m) => EventModel.fromMap(m)).toList();
  }

  Future<List<EventModel>> getEventsByDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().substring(0, 10);
    final maps = await db.query(
      'events',
      where: 'solar_date LIKE ?',
      whereArgs: ['$dateStr%'],
      orderBy: 'solar_date ASC',
    );
    return maps.map((m) => EventModel.fromMap(m)).toList();
  }

  Future<List<EventModel>> getEventsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'events',
      where: 'solar_date >= ? AND solar_date <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'solar_date ASC',
    );
    return maps.map((m) => EventModel.fromMap(m)).toList();
  }

  Future<List<EventModel>> getEventsByCategory(String category) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'events',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'solar_date ASC',
    );
    return maps.map((m) => EventModel.fromMap(m)).toList();
  }

  Future<List<EventModel>> searchEvents(String query) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'events',
      where: 'title LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'solar_date ASC',
    );
    return maps.map((m) => EventModel.fromMap(m)).toList();
  }

  Future<int> updateEvent(EventModel event) async {
    final db = await _dbHelper.database;
    return await db.update(
      'events',
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  Future<int> deleteEvent(String id) async {
    final db = await _dbHelper.database;
    return await db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllEvents() async {
    final db = await _dbHelper.database;
    return await db.delete('events');
  }

  Future<int> getEventCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM events');
    return result.first['count'] as int;
  }

  Future<Map<String, int>> getEventCountByCategory() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT category, COUNT(*) as count FROM events GROUP BY category',
    );
    return {
      for (var row in result) row['category'] as String: row['count'] as int,
    };
  }

  Future<List<Map<String, dynamic>>> getEventDensity(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      '''SELECT DATE(solar_date) as date, COUNT(*) as count 
         FROM events 
         WHERE solar_date >= ? AND solar_date <= ?
         GROUP BY DATE(solar_date)
         ORDER BY date ASC''',
      [start.toIso8601String(), end.toIso8601String()],
    );
    return result;
  }
}
