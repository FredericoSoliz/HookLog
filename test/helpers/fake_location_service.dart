import 'dart:async';

import 'package:hooklog/data/services/location_service.dart';
import 'package:latlong2/latlong.dart';

/// Location service for tests that returns a fixed position or failure.
class FakeLocationService implements LocationService {
  FakeLocationService.at(LatLng this.position) : failure = null;

  FakeLocationService.failing(LocationFailure this.failure) : position = null;

  final LatLng? position;
  final LocationFailure? failure;

  Completer<void>? pending;
  int requests = 0;
  int settingsOpened = 0;

  /// Returns the fixed position or throws the fixed failure.
  @override
  Future<LatLng> getCurrentPosition() async {
    requests++;
    if (pending != null) await pending!.future;
    if (failure != null) throw LocationException(failure!);
    return position!;
  }

  /// Counts how many times the settings were opened.
  @override
  Future<void> openAppSettings() async => settingsOpened++;
}
