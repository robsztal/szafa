import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// Wybór zdjęcia sylwetki z galerii. Null oznacza anulowanie.
class PhotoSource {
  const PhotoSource();

  /// Zdjęcie z galerii przycięte do kadru sylwetki.
  Future<String?> pickPose() async {
    final original = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      // Bez metadanych iOS nie pyta o dostęp do całej biblioteki.
      requestFullMetadata: false,
    );
    if (original == null) return null;
    final cropped = await ImageCropper().cropImage(
      sourcePath: original.path,
      aspectRatio: const CropAspectRatio(ratioX: 9, ratioY: 16),
      uiSettings: [
        IOSUiSettings(
          title: 'Dopasuj kadr',
          doneButtonTitle: 'Gotowe',
          cancelButtonTitle: 'Anuluj',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPickerButtonHidden: true,
        ),
        AndroidUiSettings(toolbarTitle: 'Dopasuj kadr', lockAspectRatio: true),
      ],
    );
    return cropped?.path;
  }
}

final photoSourceProvider = Provider<PhotoSource>((ref) => const PhotoSource());

final availableCamerasProvider =
    Provider<Future<List<CameraDescription>> Function()>(
      (ref) => availableCameras,
    );
