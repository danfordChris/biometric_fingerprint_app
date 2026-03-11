import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../analysis/frame_quality_analyzer.dart';
import '../../analysis/guidance_engine.dart';
import '../../core/constants.dart';
import '../../core/enums.dart';
import '../../models/frame_analysis.dart';
import '../../processing/fingerprint_extractor.dart';
import '../../services/camera_service.dart';
import '../../services/hand_detection_service.dart';
import '../painters/hand_overlay_painter.dart';
import '../widgets/guidance_banner.dart';
import '../widgets/quality_indicator.dart';
import 'fingerprint_results_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final CameraService _cameraService = CameraService();
  final HandDetectionService _handDetectionService = HandDetectionService();

  ScanState _scanState = ScanState.initializing;
  GuidanceType _guidance = GuidanceType.showHand;
  FrameAnalysis _analysis = FrameAnalysis.empty;

  List<Landmark>? _previousLandmarks;
  Hand? _lastHand;

  bool _isProcessingFrame = false;
  bool _isCapturing = false;
  int _readyFrames = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    unawaited(_initializePipeline());
  }

  Future<void> _initializePipeline() async {
    setState(() {
      _scanState = ScanState.initializing;
      _errorMessage = null;
    });

    final cameraPermission = await Permission.camera.request();
    if (!cameraPermission.isGranted) {
      if (!mounted) return;
      setState(() {
        _scanState = ScanState.error;
        _errorMessage = 'Camera permission is required to scan fingerprints.';
      });
      return;
    }

    try {
      await _cameraService.initialize();
      await _handDetectionService.initialize(numHands: 1);
      await _cameraService.startStream(_onFrame);

      if (!mounted) return;
      setState(() {
        _scanState = ScanState.searching;
        _guidance = GuidanceType.showHand;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _scanState = ScanState.error;
        _errorMessage = 'Failed to start scanner: $e';
      });
    }
  }

  Future<void> _onFrame(CameraImage image) async {
    if (!mounted || _isProcessingFrame || _isCapturing) return;

    _isProcessingFrame = true;
    try {
      final hands = _handDetectionService.detect(image, _cameraService.sensorOrientation);
      final hand = hands.isNotEmpty ? hands.first : null;

      final analysis = FrameQualityAnalyzer.analyze(image, hand, _previousLandmarks);
      final guidance = GuidanceEngine.evaluate(analysis);

      if (hand != null) {
        _lastHand = hand;
        _previousLandmarks = List<Landmark>.from(hand.landmarks);
      } else {
        _previousLandmarks = null;
      }

      _readyFrames = analysis.allChecksPassed ? _readyFrames + 1 : 0;

      ScanState nextState;
      if (!analysis.handDetected) {
        nextState = ScanState.searching;
      } else if (analysis.allChecksPassed) {
        nextState = ScanState.ready;
      } else {
        nextState = ScanState.detected;
      }

      if (mounted) {
        setState(() {
          _analysis = analysis;
          _guidance = guidance;
          _scanState = nextState;
        });
      }

      if (_readyFrames >= kReadyFrameCount && !_isCapturing && _lastHand != null) {
        _isCapturing = true;
        await _captureAndProcess(_lastHand!);
      }
    } finally {
      _isProcessingFrame = false;
    }
  }

  Future<void> _captureAndProcess(Hand hand) async {
    try {
      if (mounted) {
        setState(() {
          _scanState = ScanState.capturing;
          _guidance = GuidanceType.capturing;
        });
      }

      await _cameraService.stopStream();
      final captureFile = await _cameraService.capture();
      final capturedBytes = await captureFile.readAsBytes();

      if (mounted) {
        setState(() {
          _scanState = ScanState.processing;
          _guidance = GuidanceType.processing;
        });
      }

      final fingers = await FingerprintExtractor.extract(capturedBytes, hand, sensorOrientation: _cameraService.sensorOrientation);

      if (!mounted) return;
      setState(() {
        _scanState = ScanState.complete;
      });

      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FingerprintResultsScreen(fingers: fingers)));

      _readyFrames = 0;
      _analysis = FrameAnalysis.empty;
      _guidance = GuidanceType.showHand;
      _previousLandmarks = null;
      await _cameraService.startStream(_onFrame);

      if (!mounted) return;
      setState(() {
        _scanState = ScanState.searching;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _scanState = ScanState.error;
        _errorMessage = 'Capture failed: $e';
      });
    } finally {
      _isCapturing = false;
    }
  }

  @override
  void dispose() {
    _cameraService.dispose();
    _handDetectionService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_scanState == ScanState.error) {
      return Scaffold(
        appBar: AppBar(title: const Text('Fingerprint Scanner')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_errorMessage ?? 'Unknown scanner error'),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _initializePipeline, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      );
    }

    if (!_cameraService.isInitialised) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CameraPreview(_cameraService.controller),
            CustomPaint(painter: HandOverlayPainter(analysis: _analysis, sensorOrientation: _cameraService.sensorOrientation)),
            Align(
              alignment: Alignment.topCenter,
              child: GuidanceBanner(guidance: _guidance),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: QualityIndicator(analysis: _analysis, readyFrames: _readyFrames),
            ),
          ],
        ),
      ),
    );
  }
}
