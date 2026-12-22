import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;

import '../domain/pose.dart';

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

  static const _poseSide = 1080;

  File file(String relativePath) => File(p.join(root.path, relativePath));

  /// Zapisuje zdjęcie sylwetki i zwraca jego ścieżkę względną.
  Future<String> savePose(String id, String sourcePath) async {
    // Lustro zostaje w nazwie, bo takie zdjęcie inaczej się dopasowuje.
    final mark = isMirrorPhoto(sourcePath) ? mirrorMark : '';
    final path = 'poses/$id$mark.jpg';
    await file(path).parent.create(recursive: true);
    try {
      await compress(sourcePath, file(path).path, _poseSide);
    } catch (_) {
      await delete(path);
      rethrow;
    }
    return path;
  }

  /// Zapisuje maskę obok zdjęcia i zwraca jej ścieżkę względną.
  Future<String> saveMask(String photoPath, List<int> png) async {
    final path = '${p.withoutExtension(photoPath)}.mask.png';
    await file(path).writeAsBytes(png, flush: true);
    return path;
  }

  Future<void> delete(String relativePath) async {
    final target = file(relativePath);
    if (await target.exists()) await target.delete();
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
