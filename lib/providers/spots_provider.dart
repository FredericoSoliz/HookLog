import 'package:flutter/foundation.dart';

import '../data/repositories/spot_repository.dart';
import '../models/spot.dart';

/// App state with the user's fishing spots.
class SpotsProvider extends ChangeNotifier {
  SpotsProvider(this._repository);

  final SpotRepository _repository;

  List<Spot> _spots = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Spot> get spots => List.unmodifiable(_spots);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Loads all spots from the repository, recording an error if it fails.
  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _spots = await _repository.getAll();
    } catch (_) {
      _errorMessage = 'Could not load your spots.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Returns the spot with the given id, or null if there is none.
  Spot? findById(int id) {
    for (final spot in _spots) {
      if (spot.id == id) return spot;
    }
    return null;
  }

  /// Saves a new spot and adds it to the list.
  Future<Spot> add(Spot spot) async {
    final saved = await _repository.insert(spot);
    _spots = [..._spots, saved]..sort(_byName);
    notifyListeners();
    return saved;
  }

  /// Saves the changes of a spot and replaces it in the list.
  Future<void> update(Spot spot) async {
    await _repository.update(spot);
    _spots = [for (final s in _spots) s.id == spot.id ? spot : s]
      ..sort(_byName);
    notifyListeners();
  }

  /// Deletes a spot and removes it from the list.
  Future<void> delete(int id) async {
    await _repository.delete(id);
    _spots = _spots.where((s) => s.id != id).toList();
    notifyListeners();
  }

  /// Orders spots alphabetically, ignoring case.
  static int _byName(Spot a, Spot b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());
}
