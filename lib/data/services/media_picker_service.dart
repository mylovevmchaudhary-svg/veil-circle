import 'package:image_picker/image_picker.dart';

/// Abstraction over platform image picking so UI/ViewModels remain testable.
abstract class MediaPickerService {
  Future<String?> pickImageFromGallery();
  Future<String?> captureImageFromCamera();
}

/// Default ImagePicker implementation with safe platform error handling.
class DeviceMediaPickerService implements MediaPickerService {
  DeviceMediaPickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pickImageFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1440,
        imageQuality: 85,
      );
      return file?.path;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> captureImageFromCamera() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1440,
        imageQuality: 85,
      );
      return file?.path;
    } catch (_) {
      return null;
    }
  }
}
