import 'package:sqflite/sqflite.dart';

import '../../models/spot.dart';
import '../database/app_database.dart';

/// Reads and writes the user's fishing spots.
abstract class SpotRepository {
  /// Returns all spots sorted by name.
  Future<List<Spot>> getAll();

  /// Saves a new spot and returns it with its generated id.
  Future<Spot> insert(Spot spot);

  /// Saves the changes of an existing spot.
  Future<void> update(Spot spot);

  /// Deletes the spot with the given id.
  Future<void> delete(int id);
}

/// Spot repository backed by the local SQLite database.
class LocalSpotRepository implements SpotRepository {
  LocalSpotRepository(this._db);

  final Database _db;

  /// Queries every spot, ordered alphabetically ignoring case.
  @override
  Future<List<Spot>> getAll() async {
    final rows = await _db.query(
      AppDatabase.spotsTable,
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map(Spot.fromMap).toList();
  }

  /// Inserts the spot and copies the id created by SQLite into it.
  @override
  Future<Spot> insert(Spot spot) async {
    final id = await _db.insert(AppDatabase.spotsTable, spot.toMap());
    return spot.copyWith(id: id);
  }

  /// Updates the row of the spot, throwing if it has no id or does not exist.
  @override
  Future<void> update(Spot spot) async {
    if (spot.id == null) {
      throw ArgumentError('Cannot update a spot without an id.');
    }
    final count = await _db.update(
      AppDatabase.spotsTable,
      spot.toMap(),
      where: 'id = ?',
      whereArgs: [spot.id],
    );
    if (count == 0) {
      throw StateError('Spot ${spot.id} was not found.');
    }
  }

  /// Deletes the row of the spot, throwing if it does not exist.
  @override
  Future<void> delete(int id) async {
    final count = await _db.delete(
      AppDatabase.spotsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) {
      throw StateError('Spot $id was not found.');
    }
  }
}
