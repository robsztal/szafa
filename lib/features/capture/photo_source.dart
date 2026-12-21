import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// Systemowe okna wyboru i przycinania zdjęcia. Null oznacza anulowanie.
class PhotoSource {
  const PhotoSource();

  Future<String?> pickFromGallery() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      // Bez metadanych iOS nie pyta o dostęp do całej biblioteki.
      requestFullMetadata: false,
    );
    return file?.path;
  }

  Future<String?> crop(String path) async {
    final file = await ImageCropper().cropImage(
      sourcePath: path,
      uiSettings: [
        IOSUiSettings(
          title: 'Przytnij',
          doneButtonTitle: 'Gotowe',
          cancelButtonTitle: 'Anuluj',
        ),
        AndroidUiSettings(toolbarTitle: 'Przytnij', lockAspectRatio: false),
      ],
    );
    return file?.path;
  }
}

final photoSourceProvider = Provider<PhotoSource>((ref) => const PhotoSource());

final availableCamerasProvider =
    Provider<Future<List<CameraDescription>> Function()>(
      (ref) => availableCameras,
    );
