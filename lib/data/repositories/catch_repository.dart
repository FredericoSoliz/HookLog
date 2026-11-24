import 'package:sqflite/sqflite.dart';

import '../../models/catch_entry.dart';
import '../database/app_database.dart';

/// Reads and writes the user's catches.
abstract class CatchRepository {
  /// Returns all catches, newest first.
  Future<List<CatchEntry>> getAll();

  /// Saves a new catch and returns it with its generated id.
  Future<CatchEntry> insert(CatchEntry entry);

  /// Saves the changes of an existing catch.
  Future<void> update(CatchEntry entry);

  /// Deletes the catch with the given id.
  Future<void> delete(int id);
}

/// Catch repository backed by the local SQLite database.
class LocalCatchRepository implements CatchRepository {
  LocalCatchRepository(this._db);

  final Database _db;

  /// Queries every catch, ordered from the most recent to the oldest.
  @override
  Future<List<CatchEntry>> getAll() async {
    final rows = await _db.query(
      AppDatabase.catchesTable,
      orderBy: 'caught_at DESC',
    );
    return rows.map(CatchEntry.fromMap).toList();
  }

  /// Inserts the catch and copies the id created by SQLite into it.
  @override
  Future<CatchEntry> insert(CatchEntry entry) async {
    final id = await _db.insert(AppDatabase.catchesTable, entry.toMap());
    return entry.copyWith(id: id);
  }

  /// Updates the row of the catch, throwing if it has no id or does not exist.
  @override
  Future<void> update(CatchEntry entry) async {
    if (entry.id == null) {
      throw ArgumentError('Cannot update a catch without an id.');
    }
    final count = await _db.update(
      AppDatabase.catchesTable,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
    if (count == 0) {
      throw StateError('Catch ${entry.id} was not found.');
    }
  }

  /// Deletes the row of the catch, throwing if it does not exist.
  @override
  Future<void> delete(int id) async {
    final count = await _db.delete(
      AppDatabase.catchesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) {
      throw StateError('Catch $id was not found.');
    }
  }
}
