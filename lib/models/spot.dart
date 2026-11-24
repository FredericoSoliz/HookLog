import 'spot_type.dart';

/// A fishing spot saved by the user on the map.
class Spot {
  const Spot({
    this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    this.notes,
    this.isFavorite = false,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final SpotType type;
  final double latitude;
  final double longitude;
  final String? notes;
  final bool isFavorite;
  final DateTime createdAt;

  /// Creates a spot from a database row.
  factory Spot.fromMap(Map<String, dynamic> map) {
    return Spot(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: SpotType.values.byName(map['type'] as String),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      notes: map['notes'] as String?,
      isFavorite: map['is_favorite'] == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Converts the spot to a database row.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'type': type.name,
      'latitude': latitude,
      'longitude': longitude,
      'notes': notes,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  /// Returns a copy of the spot with the given fields replaced.
  Spot copyWith({
    int? id,
    String? name,
    SpotType? type,
    double? latitude,
    double? longitude,
    String? notes,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return Spot(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
