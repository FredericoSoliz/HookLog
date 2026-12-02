import 'dart:io';

import 'package:hooklog/data/services/photo_storage.dart';
import 'package:image_picker/image_picker.dart';

/// Photo storage for tests that returns fixed names and records deletions.
class FakePhotoStorage implements PhotoStorage {
  String? nextPhoto;
  PhotoException? failure;
  final List<ImageSource> requests = [];
  final List<String> deleted = [];

  /// Returns the next fixed photo name or throws the fixed failure.
  @override
  Future<String?> pick(ImageSource source) async {
    requests.add(source);
    if (failure != null) throw failure!;
    return nextPhoto;
  }

  /// Returns a file path that does not exist on disk.
  @override
  File fileFor(String name) => File('test_photos/$name');

  /// Records the name of the deleted photo.
  @override
  Future<void> delete(String name) async => deleted.add(name);
}
