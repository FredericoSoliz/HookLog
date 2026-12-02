import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Error shown to the user when a photo cannot be taken or saved.
class PhotoException implements Exception {
  const PhotoException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Returns the message for an image_picker error code.
String photoErrorMessage(String code) {
  switch (code) {
    case 'camera_access_denied':
      return 'Camera permission was denied.';
    case 'photo_access_denied':
      return 'Photo access was denied.';
    default:
      return 'Could not get the photo. Try again.';
  }
}

/// Takes or chooses catch photos and keeps copies in the app folder.
abstract class PhotoStorage {
  /// Lets the user take or choose a photo and returns the saved file name,
  /// or null when the user cancels.
  Future<String?> pick(ImageSource source);

  /// Returns the file of a saved photo.
  File fileFor(String name);

  /// Deletes a saved photo, doing nothing if it is already gone.
  Future<void> delete(String name);
}

/// Photo storage in the app documents folder, using image_picker.
class LocalPhotoStorage implements PhotoStorage {
  LocalPhotoStorage(this.directory, {ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final Directory directory;
  final ImagePicker _picker;

  static const double maxSize = 1600;
  static const int quality = 85;

  /// Creates, if needed, and returns the folder where photos are kept.
  static Future<Directory> openDirectory() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory(p.join(documents.path, 'photos')).create(recursive: true);
  }

  /// Opens the camera or gallery and saves a copy of the chosen photo.
  @override
  Future<String?> pick(ImageSource source) async {
    final XFile? picked;
    try {
      picked = await _picker.pickImage(
        source: source,
        maxWidth: maxSize,
        maxHeight: maxSize,
        imageQuality: quality,
      );
    } on PlatformException catch (error) {
      throw PhotoException(photoErrorMessage(error.code));
    }
    if (picked == null) return null;
    return importFile(picked.path);
  }

  /// Copies the file at [path] into the photos folder and returns its name.
  Future<String> importFile(String path, {DateTime? now}) async {
    final time = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final name = 'catch_$time${p.extension(path).toLowerCase()}';
    try {
      await File(path).copy(p.join(directory.path, name));
    } on FileSystemException {
      throw const PhotoException('Could not save the photo.');
    }
    return name;
  }

  /// Returns the file of a saved photo inside the photos folder.
  @override
  File fileFor(String name) => File(p.join(directory.path, name));

  /// Deletes a saved photo, ignoring files that no longer exist.
  @override
  Future<void> delete(String name) async {
    try {
      await fileFor(name).delete();
    } on FileSystemException {
      return;
    }
  }
}
