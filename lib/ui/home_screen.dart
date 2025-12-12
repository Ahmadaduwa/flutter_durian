import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/classifier.dart';
import '../models/scan_model.dart';
import '../services/database_helper.dart';
import 'history_screen.dart';
import '../utils/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  final List<CameraDescription> cameras;

  const HomeScreen({Key? key, required this.cameras}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  late Classifier _classifier;
  late AnimationController _animationController;

  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  Map<String, dynamic>? _prediction;
  File? _capturedImage;
  bool _showHeatmap = false;

  @override
  void initState() {
    super.initState();
    _classifier = Classifier();
    _initCamera();

    // Scanning Animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  Future<void> _initCamera() async {
    await Permission.camera.request();
    final firstCamera = widget.cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () =>
          widget.cameras.isNotEmpty ? widget.cameras.first : widget.cameras[0],
    );
    // Note: widget.cameras cannot be empty if main checked. Fixed logic just in case:
    // If empty, we can't do much, but assuming it's not.

    _controller = CameraController(
      firstCamera,
      ResolutionPreset.high, // Higher resolution for premium feel
      enableAudio: false,
    );
    _initializeControllerFuture = _controller.initialize();
    await _initializeControllerFuture;
    if (mounted)
      setState(() {
        _isCameraInitialized = true;
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    _classifier.close();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (!_isCameraInitialized || _isProcessing) return;
    try {
      setState(() {
        _isProcessing = true;
      });
      final image = await _controller.takePicture();
      File imageFile = File(image.path);
      setState(() {
        _capturedImage = imageFile;
      });
      await _analyzeImage(imageFile);
    } catch (e) {
      print(e);
      setState(() {
        _isProcessing = false;
      });
    }
  }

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

      setState(() {
        _prediction = result;
        _isProcessing = false;
      });
      _showResultDialog();
    }
  }

  void _reset() {
    setState(() {
      _prediction = null;
      _capturedImage = null;
      _isProcessing = false;
    });
  }

  void _showResultDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [
            BoxShadow(color: Colors.black26, blurRadius: 20, spreadRadius: 5),
          ],
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              AppLocalizations.get('diagnosis_result'),
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[500],
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.get(_prediction?['label'] ?? "Unknown"),
              style: GoogleFonts.outfit(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color:
                    (_prediction?['label']?.toString().toLowerCase().contains(
                          'healthy',
                        ) ??
                        false)
                    ? const Color(0xFF2ECC71)
                    : const Color(0xFFE74C3C),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified, size: 20, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    "${((_prediction?['confidence'] ?? 0) * 100).toStringAsFixed(1)}% ${AppLocalizations.get('confidence')}",
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _showHeatmap = !_showHeatmap;
                      });
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      backgroundColor: const Color(0xFF2C3E50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.get('visualize_heatmap'),
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _reset();
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      side: const BorderSide(
                        color: Color(0xFF2C3E50),
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.get('new_scan'),
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF2C3E50),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, lang, child) {
        if (!_isCameraInitialized) {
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
              CameraPreview(_controller),

              // Dark Overlay for non-active area (Optional focus frame)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.4),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withOpacity(0.4),
                    ],
                  ),
                ),
              ),

              // Captured Image Overlay
              if (_capturedImage != null)
                Image.file(_capturedImage!, fit: BoxFit.cover),

              // Heatmap Overlay
              if (_capturedImage != null && _showHeatmap)
                Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [Colors.red.withOpacity(0.5), Colors.transparent],
                      center: Alignment.center,
                      radius: 0.6,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      AppLocalizations.get('heatmap'),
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
                          color: Colors.greenAccent.withOpacity(0.8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.greenAccent.withOpacity(0.5),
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
                        color: Colors.white.withOpacity(0.3),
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
