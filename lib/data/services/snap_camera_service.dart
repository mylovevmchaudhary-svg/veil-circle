import 'package:camera/camera.dart';

/// Abstraction around device camera discovery so UI & widget tests remain
/// decoupled from hardware platform channels.
abstract class SnapCameraService {
  Future<List<CameraDescription>> getAvailableCameras();
}

/// Real device camera service backed by `package:camera`.
class DeviceSnapCameraService implements SnapCameraService {
  const DeviceSnapCameraService();

  @override
  Future<List<CameraDescription>> getAvailableCameras() async {
    try {
      return await availableCameras();
    } catch (_) {
      return <CameraDescription>[];
    }
  }
}
