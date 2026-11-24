import 'dart:convert';

import 'fishing_technique.dart';
import 'weather_snapshot.dart';

/// A fish caught by the user, with where, when and how it was caught.
class CatchEntry {
  const CatchEntry({
    this.id,
    required this.species,
    this.weightKg,
    this.lengthCm,
    this.bait,
    this.technique,
    required this.caughtAt,
    required this.latitude,
    required this.longitude,
    this.spotId,
    this.photoFile,
    this.released = false,
    this.notes,
    this.weather,
  });

  final int? id;
  final String species;
  final double? weightKg;
  final double? lengthCm;
  final String? bait;
  final FishingTechnique? technique;
  final DateTime caughtAt;
  final double latitude;
  final double longitude;
  final int? spotId;
  final String? photoFile;
  final bool released;
  final String? notes;
  final WeatherSnapshot? weather;

  /// Creates a catch from a database row.
  factory CatchEntry.fromMap(Map<String, dynamic> map) {
    final technique = map['technique'] as String?;
    final weatherJson = map['weather_json'] as String?;
    return CatchEntry(
      id: map['id'] as int?,
      species: map['species'] as String,
      weightKg: (map['weight_kg'] as num?)?.toDouble(),
      lengthCm: (map['length_cm'] as num?)?.toDouble(),
      bait: map['bait'] as String?,
      technique: technique == null
          ? null
          : FishingTechnique.values.byName(technique),
      caughtAt: DateTime.parse(map['caught_at'] as String),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      spotId: map['spot_id'] as int?,
      photoFile: map['photo_file'] as String?,
      released: map['released'] == 1,
      notes: map['notes'] as String?,
      weather: weatherJson == null
          ? null
          : WeatherSnapshot.fromJson(
              jsonDecode(weatherJson) as Map<String, dynamic>,
            ),
    );
  }

  /// Converts the catch to a database row.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'species': species,
      'weight_kg': weightKg,
      'length_cm': lengthCm,
      'bait': bait,
      'technique': technique?.name,
      'caught_at': caughtAt.toUtc().toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'spot_id': spotId,
      'photo_file': photoFile,
      'released': released ? 1 : 0,
      'notes': notes,
      'weather_json': weather == null ? null : jsonEncode(weather!.toJson()),
    };
  }

  /// Returns a copy of the catch with the given fields replaced.
  CatchEntry copyWith({
    int? id,
    String? species,
    double? weightKg,
    double? lengthCm,
    String? bait,
    FishingTechnique? technique,
    DateTime? caughtAt,
    double? latitude,
    double? longitude,
    int? spotId,
    String? photoFile,
    bool? released,
    String? notes,
    WeatherSnapshot? weather,
  }) {
    return CatchEntry(
      id: id ?? this.id,
      species: species ?? this.species,
      weightKg: weightKg ?? this.weightKg,
      lengthCm: lengthCm ?? this.lengthCm,
      bait: bait ?? this.bait,
      technique: technique ?? this.technique,
      caughtAt: caughtAt ?? this.caughtAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      spotId: spotId ?? this.spotId,
      photoFile: photoFile ?? this.photoFile,
      released: released ?? this.released,
      notes: notes ?? this.notes,
      weather: weather ?? this.weather,
    );
  }
}
