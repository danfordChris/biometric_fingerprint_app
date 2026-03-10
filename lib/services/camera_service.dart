import 'package:camera/camera.dart';

/// Manages the device camera lifecycle: initialisation, image streaming,
/// high-resolution capture, and disposal.
class CameraService {
  CameraController? _controller;
  bool _isStreaming = false;
  bool _isTransitioningStream = false;

  /// The underlying controller - available only after [initialize].
  CameraController get controller {
    assert(_controller != null, 'CameraService not initialised');
    return _controller!;
  }

  /// Whether the camera has been successfully initialised.
  bool get isInitialised => _controller?.value.isInitialized ?? false;

  /// Whether the image stream is currently running.
  bool get isStreaming => _isStreaming;

  /// Sensor orientation reported by the camera hardware.
  int get sensorOrientation => _controller!.description.sensorOrientation;

  /// Lens direction of the active camera.
  CameraLensDirection get lensDirection => _controller!.description.lensDirection;

  /// Initialise the rear camera at high resolution with audio disabled.
  Future<void> initialize() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      throw CameraException('noCameras', 'No cameras available on this device');
    }

    final camera = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);

    _controller = CameraController(camera, ResolutionPreset.high, enableAudio: false, imageFormatGroup: ImageFormatGroup.yuv420);

    await _controller!.initialize();
  }

  /// Start the raw image stream. [onFrame] is called for every frame.
  Future<void> startStream(void Function(CameraImage) onFrame) async {
    final controller = _controller;
    if (controller == null || _isStreaming || _isTransitioningStream) return;

    _isTransitioningStream = true;
    try {
      await controller.startImageStream(onFrame);
      _isStreaming = true;
    } on CameraException catch (e) {
      if (e.code != 'A camera has started streaming images.') {
        rethrow;
      }
      _isStreaming = true;
    } finally {
      _isTransitioningStream = false;
    }
  }

  /// Stop the image stream (required before [capture]).
  Future<void> stopStream() async {
    final controller = _controller;
    if (controller == null || !_isStreaming || _isTransitioningStream) return;

    _isTransitioningStream = true;
    try {
      await controller.stopImageStream();
    } on CameraException catch (e) {
      if (e.code != 'No camera is streaming images') {
        rethrow;
      }
    } finally {
      _isStreaming = false;
      _isTransitioningStream = false;
    }
  }

  /// Take a high-resolution still picture.
  /// The stream is stopped before capture if needed.
  Future<XFile> capture() async {
    final controller = _controller;
    if (controller == null) {
      throw CameraException('notInitialized', 'Camera is not initialized');
    }

    if (_isStreaming) {
      await stopStream();
    }

    return controller.takePicture();
  }

  /// Release all camera resources.
  void dispose() {
    _controller?.dispose();
    _controller = null;
    _isStreaming = false;
    _isTransitioningStream = false;
  }
}
