import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/services/photo_storage.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory photos;
  late LocalPhotoStorage storage;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('hooklog_test');
    photos = await Directory(p.join(root.path, 'photos')).create();
    storage = LocalPhotoStorage(photos);
  });

  tearDown(() => root.delete(recursive: true));

  group('photoErrorMessage', () {
    test('explains a denied camera or gallery', () {
      expect(
        photoErrorMessage('camera_access_denied'),
        'Camera permission was denied.',
      );
      expect(
        photoErrorMessage('photo_access_denied'),
        'Photo access was denied.',
      );
    });

    test('has a general message for other errors', () {
      expect(
        photoErrorMessage('no_available_camera'),
        'Could not get the photo. Try again.',
      );
    });
  });

  group('importFile', () {
    test('copies the photo into the folder with a new name', () async {
      final source = File(p.join(root.path, 'IMG_001.JPG'));
      await source.writeAsBytes([1, 2, 3]);

      final name = await storage.importFile(
        source.path,
        now: DateTime.fromMillisecondsSinceEpoch(1000),
      );

      expect(name, 'catch_1000.jpg');
      expect(await storage.fileFor(name).readAsBytes(), [1, 2, 3]);
      expect(await source.exists(), isTrue);
    });

    test('throws when the photo cannot be read', () {
      expect(
        storage.importFile(p.join(root.path, 'missing.jpg')),
        throwsA(isA<PhotoException>()),
      );
    });
  });

  group('delete', () {
    test('removes the saved photo', () async {
      final file = storage.fileFor('catch_1.jpg');
      await file.writeAsBytes([1]);

      await storage.delete('catch_1.jpg');

      expect(await file.exists(), isFalse);
    });

    test('does nothing when the photo is already gone', () async {
      await expectLater(storage.delete('catch_2.jpg'), completes);
    });
  });

  test('fileFor points inside the photos folder', () {
    expect(
      storage.fileFor('catch_3.jpg').path,
      p.join(photos.path, 'catch_3.jpg'),
    );
  });
}
