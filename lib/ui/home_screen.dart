import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/classifier.dart';
import '../models/scan_model.dart';
import '../services/database_helper.dart';
import '../utils/app_localizations.dart';

import 'widgets/scan_result_dialog.dart';
import 'widgets/heatmap_painter.dart';

class HomeScreen extends StatefulWidget {
  final List<CameraDescription> cameras;
  final bool isActive; // Added

  const HomeScreen({super.key, required this.cameras, required this.isActive});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _controller; // Made nullable
  Future<void>? _initializeControllerFuture; // Made nullable
  late Classifier _classifier;
  late AnimationController _animationController;

  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  Map<String, dynamic>? _prediction;
  File? _capturedImage;
  bool _showHeatmap = false;
  List<List<double>>? _heatmapGrid;

  @override
  void initState() {
    super.initState();
    _classifier = Classifier();
    // Do NOT init camera here immediately, check isActive
    if (widget.isActive) {
      _initCamera();
    }

    // Scanning Animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _initCamera();
      } else {
        _disposeCamera();
      }
    }
  }

  Future<void> _initCamera() async {
    if (_isCameraInitialized) return; // Already ON

    await _classifier.init();
    await Permission.camera.request();
    if (widget.cameras.isEmpty) return;

    final firstCamera = widget.cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => widget.cameras.first,
    );

    _controller = CameraController(
      firstCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );
    _initializeControllerFuture = _controller!.initialize();

    try {
      await _initializeControllerFuture;
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint("Camera init error: $e");
    }
  }

  void _disposeCamera({bool fromDispose = false}) {
    _controller?.dispose();
    _controller = null;
    if (!fromDispose && mounted) {
      setState(() {
        _isCameraInitialized = false;
      });
    } else {
      _isCameraInitialized = false;
    }
  }

  @override
  void dispose() {
    _disposeCamera(fromDispose: true);
    _classifier.close();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (!_isCameraInitialized || _isProcessing || _controller == null) return;
    try {
      setState(() {
        _isProcessing = true;
      });
      final image = await _controller!.takePicture();
      File imageFile = File(image.path);
      setState(() {
        _capturedImage = imageFile;
      });
      await _analyzeImage(imageFile);
    } catch (e) {
      debugPrint(e.toString());
      setState(() {
        _isProcessing = false;
      });
    }
  }

  // ... existing code ...

  Future<void> _analyzeImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final img.Image? decodedImage = img.decodeImage(bytes);
    if (decodedImage != null) {
      final result = await _classifier.predict(decodedImage);

      // Save to Database
      if (result != null) {
        final scan = ScanModel(
          imagePath: imageFile.path,
          label: result['label'] as String,
          confidence: result['confidence'] as double,
          timestamp: DateTime.now().millisecondsSinceEpoch,
        );
        await DatabaseHelper().insertScan(scan);
      }

      if (mounted) {
        setState(() {
          _prediction = result;
          _heatmapGrid = result?['heatmap']; // Capture heatmap
          _isProcessing = false;
        });
        _showResultDialog();
      }
    }
  }

  void _reset() {
    setState(() {
      _prediction = null;
      _capturedImage = null;
      _heatmapGrid = null;
      _isProcessing = false;
    });
  }

  void _showResultDialog() {
    if (_prediction == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ScanResultDialog(
        prediction: _prediction!,
        onReset: _reset,
        showHeatmap: _showHeatmap,
        onHeatmapToggle: (value) {
          setState(() {
            _showHeatmap = value;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, lang, child) {
        if (!_isCameraInitialized || _controller == null) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator(color: Colors.green)),
          );
        }

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Camera Preview
              CameraPreview(_controller!),

              // Dark Overlay for non-active area (Optional focus frame)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.4),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.4),
                    ],
                  ),
                ),
              ),

              // Captured Image Overlay
              if (_capturedImage != null)
                Image.file(_capturedImage!, fit: BoxFit.cover),

              // Heatmap Overlay
              if (_capturedImage != null && _showHeatmap)
                _heatmapGrid != null
                    ? CustomPaint(
                        painter: HeatmapPainter(_heatmapGrid!),
                        child: Container(),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              Colors.red.withValues(alpha: 0.5),
                              Colors.transparent,
                            ],
                            center: Alignment.center,
                            radius: 0.6,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            AppLocalizations.get('heatmap_unavailable'),
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),

              // Scanning Line Animation (Only when active and NOT processing)
              if (_capturedImage == null && !_isProcessing)
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return Positioned(
                      top:
                          MediaQuery.of(context).size.height * 0.2 +
                          (_animationController.value *
                              MediaQuery.of(context).size.height *
                              0.4),
                      left: 20,
                      right: 20,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withValues(alpha: 0.8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.greenAccent.withValues(alpha: 0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              // Focus Frame
              if (_capturedImage == null)
                Center(
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.7,
                    height: MediaQuery.of(context).size.width * 0.7,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Stack(
                      children: [
                        // Corners
                        // Top Left
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Container(
                            width: 20,
                            height: 4,
                            color: Colors.greenAccent,
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Container(
                            width: 4,
                            height: 20,
                            color: Colors.greenAccent,
                          ),
                        ),
                        // Top Right
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            width: 20,
                            height: 4,
                            color: Colors.greenAccent,
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            width: 4,
                            height: 20,
                            color: Colors.greenAccent,
                          ),
                        ),
                        // Bottom Left
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Container(
                            width: 20,
                            height: 4,
                            color: Colors.greenAccent,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Container(
                            width: 4,
                            height: 20,
                            color: Colors.greenAccent,
                          ),
                        ),
                        // Bottom Right
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 20,
                            height: 4,
                            color: Colors.greenAccent,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 4,
                            height: 20,
                            color: Colors.greenAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Processing Indicator
              if (_isProcessing)
                Container(
                  color: Colors.black54,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: Colors.greenAccent,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.get('analyzing'),
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Main Controls
              if (!_isProcessing)
                Positioned(
                  bottom: 60,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _capturedImage == null
                        ? GestureDetector(
                            onTap: _takePicture,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 4,
                                ),
                              ),
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.black,
                                  size: 32,
                                ),
                              ),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: _showResultDialog,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              AppLocalizations.get('show_result'),
                              style: GoogleFonts.outfit(
                                color: Colors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                  ),
                ),

              // Header
              Positioned(
                top: 50,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      AppLocalizations.get('app_name'),
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
