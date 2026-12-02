import 'package:flutter/foundation.dart';

import '../data/repositories/catch_repository.dart';
import '../data/services/photo_storage.dart';
import '../models/catch_entry.dart';

/// App state with the user's catches.
class CatchesProvider extends ChangeNotifier {
  CatchesProvider(this._repository, this._photos);

  final CatchRepository _repository;
  final PhotoStorage _photos;

  List<CatchEntry> _catches = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CatchEntry> get catches => List.unmodifiable(_catches);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Species already logged, without repeats, in alphabetical order.
  List<String> get knownSpecies {
    final byKey = <String, String>{};
    for (final entry in _catches) {
      byKey.putIfAbsent(entry.species.toLowerCase(), () => entry.species);
    }
    final species = byKey.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return species;
  }

  /// Loads all catches from the repository, recording an error if it fails.
  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _catches = await _repository.getAll();
    } catch (_) {
      _errorMessage = 'Could not load your catches.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Returns how many catches are linked to the spot with the given id.
  int countForSpot(int spotId) {
    return _catches.where((entry) => entry.spotId == spotId).length;
  }

  /// Returns the catch with the given id, or null if there is none.
  CatchEntry? findById(int id) {
    for (final entry in _catches) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  /// Saves a new catch and adds it to the list.
  Future<CatchEntry> add(CatchEntry entry) async {
    final saved = await _repository.insert(entry);
    _catches = [..._catches, saved]..sort(_newestFirst);
    notifyListeners();
    return saved;
  }

  /// Saves the changes of a catch and replaces it in the list.
  Future<void> update(CatchEntry entry) async {
    await _repository.update(entry);
    _catches = [for (final c in _catches) c.id == entry.id ? entry : c]
      ..sort(_newestFirst);
    notifyListeners();
  }

  /// Deletes a catch with its photo and removes it from the list.
  Future<void> delete(int id) async {
    final photo = findById(id)?.photoFile;
    await _repository.delete(id);
    if (photo != null) await _photos.delete(photo);
    _catches = _catches.where((c) => c.id != id).toList();
    notifyListeners();
  }

  /// Orders catches from the most recent to the oldest.
  static int _newestFirst(CatchEntry a, CatchEntry b) =>
      b.caughtAt.compareTo(a.caughtAt);
}
