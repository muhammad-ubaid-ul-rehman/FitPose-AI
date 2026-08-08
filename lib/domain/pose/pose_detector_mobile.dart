import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart'
    as mlkit;
import '../../core/constants/exercise_config.dart';
import '../../data/models/pose_landmark_model.dart';
import 'pose_detector.dart';

/// Phase-1 target implementation (Android/iOS) using
/// `camera` + `google_mlkit_pose_detection`. Ported from
/// mobile/app/core/pose_detector.py + tflite_pose.py, swapping MediaPipe
/// (desktop/Python) for ML Kit (mobile/Dart) — both use the same
/// 33-point body landmark scheme, so [_toPoseFrame] below maps 1:1 onto
/// the LandmarkNames used by every ExerciseValidator.
///
/// ⚠️ CAVEAT: camera-frame -> InputImage conversion (rotation + byte
/// plane layout) is genuinely platform/device-sensitive. This is a
/// best-effort, standard-pattern implementation — it has NOT been run
/// on a physical device from this environment (no Flutter/Android
/// toolchain available here). Verify on a real Android and iOS device
/// before relying on it; camera image rotation is the most likely thing
/// to need adjustment per-device.
class PoseDetectorMobile implements PoseDetector {
  CameraController? _cameraController;
  mlkit.PoseDetector? _mlKitDetector;
  final StreamController<PoseFrameModel> _controller =
      StreamController<PoseFrameModel>.broadcast();
  bool _isProcessing = false;
  bool _disposed = false;

  static const Map<mlkit.PoseLandmarkType, String> _landmarkNameMap = {
    mlkit.PoseLandmarkType.nose: LandmarkNames.nose,
    mlkit.PoseLandmarkType.leftShoulder: LandmarkNames.leftShoulder,
    mlkit.PoseLandmarkType.rightShoulder: LandmarkNames.rightShoulder,
    mlkit.PoseLandmarkType.leftElbow: LandmarkNames.leftElbow,
    mlkit.PoseLandmarkType.rightElbow: LandmarkNames.rightElbow,
    mlkit.PoseLandmarkType.leftWrist: LandmarkNames.leftWrist,
    mlkit.PoseLandmarkType.rightWrist: LandmarkNames.rightWrist,
    mlkit.PoseLandmarkType.leftHip: LandmarkNames.leftHip,
    mlkit.PoseLandmarkType.rightHip: LandmarkNames.rightHip,
    mlkit.PoseLandmarkType.leftKnee: LandmarkNames.leftKnee,
    mlkit.PoseLandmarkType.rightKnee: LandmarkNames.rightKnee,
    mlkit.PoseLandmarkType.leftAnkle: LandmarkNames.leftAnkle,
    mlkit.PoseLandmarkType.rightAnkle: LandmarkNames.rightAnkle,
    mlkit.PoseLandmarkType.leftHeel: LandmarkNames.leftHeel,
    mlkit.PoseLandmarkType.rightHeel: LandmarkNames.rightHeel,
  };

  @override
  Future<void> initialize() async {
    final cameras = await availableCameras();
    final camera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
    await _cameraController!.initialize();

    _mlKitDetector = mlkit.PoseDetector(
      options: mlkit.PoseDetectorOptions(
        mode: mlkit.PoseDetectionMode.stream,
      ),
    );

    await _cameraController!.startImageStream(_onCameraImage);
  }

  Future<void> _onCameraImage(CameraImage image) async {
    if (_isProcessing || _disposed || _mlKitDetector == null) return;
    _isProcessing = true;
    try {
      final inputImage = _toInputImage(image);
      if (inputImage == null) return;

      final poses = await _mlKitDetector!.processImage(inputImage);
      if (poses.isNotEmpty && !_controller.isClosed) {
        _controller.add(_toPoseFrame(poses.first));
      }
    } catch (e) {
      debugPrint('PoseDetectorMobile frame error: $e');
    } finally {
      _isProcessing = false;
    }
  }

  /// Converts a CameraImage to ML Kit's InputImage. Android path
  /// concatenates the NV21 planes; iOS passes the single BGRA8888 plane.
  /// Rotation is read from the camera sensor orientation.
  mlkit.InputImage? _toInputImage(CameraImage image) {
    final camera = _cameraController?.description;
    if (camera == null) return null;

    final rotation =
        mlkit.InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
            mlkit.InputImageRotation.rotation0deg;

    final format = Platform.isAndroid
        ? mlkit.InputImageFormat.nv21
        : mlkit.InputImageFormat.bgra8888;

    final bytes = Platform.isAndroid
        ? _concatenatePlanes(image.planes)
        : image.planes.first.bytes;

    return mlkit.InputImage.fromBytes(
      bytes: bytes,
      metadata: mlkit.InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final builder = BytesBuilder();
    for (final plane in planes) {
      builder.add(plane.bytes);
    }
    return builder.toBytes();
  }

  PoseFrameModel _toPoseFrame(mlkit.Pose pose) {
    final landmarks = <String, PoseLandmarkModel>{};
    pose.landmarks.forEach((type, lm) {
      final name = _landmarkNameMap[type];
      if (name == null) return; // not one of the 15 points our rules use
      landmarks[name] = PoseLandmarkModel(
        name: name,
        x: lm.x,
        y: lm.y,
        z: lm.z,
        likelihood: lm.likelihood,
      );
    });
    return PoseFrameModel(landmarks: landmarks, timestamp: DateTime.now());
  }

  @override
  Stream<PoseFrameModel> get frames => _controller.stream;

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _cameraController?.stopImageStream();
    await _cameraController?.dispose();
    await _mlKitDetector?.close();
    await _controller.close();
  }
}
