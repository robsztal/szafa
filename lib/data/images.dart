import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;

/// Zapisuje JPEG tak, by krótszy bok miał najwyżej [shortSide] pikseli.
typedef CompressImage = Future<void> Function(
  String source,
  String target,
  int shortSide,
);

/// Pliki zdjęć w katalogu aplikacji. Na zewnątrz podaje ścieżki względne.
class ImageStore {
  ImageStore(this.root, {this.compress = _compressJpeg});

  final Directory root;
  final CompressImage compress;

  static const _photoSide = 900; // zdjęcie 3:4 ma wtedy 900×1200
  static const _thumbSide = 480; // kafelek ok. 160 pt na ekranie 3x

  String _photoPath(String id) => 'items/$id.jpg';
  String _thumbPath(String id) => 'items/${id}_thumb.jpg';

  File photo(String relativePath) => File(p.join(root.path, relativePath));
  File thumb(String id) => photo(_thumbPath(id));

  /// Zapisuje zdjęcie i miniaturę, zwraca ścieżkę zdjęcia.
  Future<String> save(String id, String sourcePath) async {
    final path = _photoPath(id);
    await photo(path).parent.create(recursive: true);
    try {
      await compress(sourcePath, photo(path).path, _photoSide);
      await compress(sourcePath, thumb(id).path, _thumbSide);
    } catch (_) {
      await delete(id);
      rethrow;
    }
    return path;
  }

  Future<void> delete(String id) async {
    for (final file in [photo(_photoPath(id)), thumb(id)]) {
      if (await file.exists()) await file.delete();
    }
  }
}

// EXIF (m.in. lokalizacja) nie jest przenoszony do zapisanego pliku.
Future<void> _compressJpeg(String source, String target, int shortSide) async {
  final result = await FlutterImageCompress.compressAndGetFile(
    source,
    target,
    minWidth: shortSide,
    minHeight: shortSide,
    quality: 80,
  );
  if (result == null) {
    throw FileSystemException('Nie udało się zapisać zdjęcia', source);
  }
}
