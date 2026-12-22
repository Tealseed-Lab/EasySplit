import 'package:camera/camera.dart';
import 'package:easysplit_flutter/common/services/interfaces/image_service.dart';
import 'package:easysplit_flutter/common/services/log_service.dart';
import 'package:injectable/injectable.dart';
import 'package:mobx/mobx.dart';
import 'package:permission_handler/permission_handler.dart';

part 'camera_store.g.dart';

@Singleton()
class CameraStore = CameraStoreBase with _$CameraStore;

abstract class CameraStoreBase with Store {
  final ImageService _imageService;

  @readonly
  List<CameraDescription> _cameras = [];

  @readonly
  CameraController? _controller;

  @readonly
  bool _isCameraAvailable = true;

  @readonly
  bool _isCheckingPermissions = true;

  @readonly
  bool _isControllerDisposed = true;

  @readonly
  bool _isPermissionDenied = false;

  @readonly
  bool _firstTimeInitialized = false;

  CameraStoreBase(
    this._imageService,
  );

  @action
  Future<void> checkPermissionsAndInitializeCamera({bool init = false}) async {
    _isCheckingPermissions = true;
    LogService.i("Checking camera permissions...");

    var cameraStatus = await Permission.camera.status;
    if (init && cameraStatus.isDenied) {
      cameraStatus = await Permission.camera.request();
      LogService.i("Requesting camera permissions...");
    }

    if (cameraStatus.isGranted) {
      await initializeCamera();
    } else {
      _isCameraAvailable = false;
      _isPermissionDenied = true;
    }

    _firstTimeInitialized = true;
    _isCheckingPermissions = false;
  }

  @action
  Future<void> initializeCamera() async {
    try {
      LogService.i("Initializing camera...");
      _cameras = await availableCameras();
      LogService.i("Number of available cameras: ${_cameras.length}");
      if (_cameras.isNotEmpty) {
        _controller = CameraController(_cameras[0], ResolutionPreset.ultraHigh,
            enableAudio: false);

        await _controller?.initialize();
        if (_controller != null && _controller!.value.isInitialized) {
          _isControllerDisposed = false;
          _isCameraAvailable = true;
          _isPermissionDenied = false;
        } else {
          _isCameraAvailable = false;
        }
      } else {
        _isCameraAvailable = false;
      }
    } catch (e) {
      LogService.e("Error initializing camera: $e");
      _isCameraAvailable = false;
    }
  }

  @action
  Future<void> disposeController() async {
    if (_controller != null && !_isControllerDisposed) {
      LogService.i("Disposing camera controller...");
      await _controller?.dispose();
      _isControllerDisposed = true;
    }
  }

  @action
  Future<XFile?> capturePhoto() async {
    if (_controller != null &&
        _controller!.value.isInitialized &&
        !_isControllerDisposed) {
      try {
        final XFile picture = await _controller!.takePicture();
        LogService.i("Picture captured: ${picture.path}");
        final compressedFile =
            await _imageService.compressAndCorrectOrientation(picture);
        return compressedFile;
      } catch (e) {
        LogService.e("Error taking picture: $e");
        return null;
      }
    } else {
      LogService.e("Camera is not initialized or controller is disposed.");
      return null;
    }
  }
}
