import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class Classifier {
  Interpreter? _interpreter;
  List<String>? _labels;

  static const String modelFileName = "assets/model.tflite";
  static const String labelFileName = "assets/labels.txt";

  bool _isBusy = false;

  Classifier() {
    _loadModel();
    _loadLabels();
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset(modelFileName);
      print('Interpreter loaded successfully');
    } catch (e) {
      print('Error loading model: $e');
    }
  }

  Future<void> _loadLabels() async {
    try {
      final labelData = await rootBundle.loadString(labelFileName);
      _labels = labelData
          .split('\n')
          .where((s) => s.trim().isNotEmpty)
          .toList();
      print('Labels loaded: ${_labels?.length}');
    } catch (e) {
      print('Error loading labels: $e');
    }
  }

  Future<Map<String, dynamic>?> predict(img.Image image) async {
    if (_interpreter == null || _labels == null) {
      print('Interpreter or labels not loaded');
      return null;
    }
    if (_isBusy) return null;
    _isBusy = true;

    try {
      // 1. Preprocess: Resize to 224x224
      img.Image resizedImage = img.copyResize(image, width: 224, height: 224);

      // 2. Convert to Float32 List [1, 224, 224, 3]
      // Normalization: (pixel / 255.0)
      var input = _imageToFloat32List(resizedImage);

      // 3. Output buffer [1, num_classes]
      var outputBuffer = List.generate(
        1,
        (index) => List.filled(_labels!.length, 0.0),
      );

      // 4. Run Inference
      _interpreter!.run(input, outputBuffer);

      // 5. Postprocess: Apply Softmax if needed (Model returns logits)
      var result = _softmax(outputBuffer[0]);

      int maxIndex = -1;
      double maxScore = -1.0;

      for (int i = 0; i < result.length; i++) {
        if (result[i] > maxScore) {
          maxScore = result[i];
          maxIndex = i;
        }
      }

      String label = (maxIndex != -1 && maxIndex < _labels!.length)
          ? _labels![maxIndex]
          : "Unknown";

      _isBusy = false;
      return {'label': label, 'confidence': maxScore, 'index': maxIndex};
    } catch (e) {
      print('Error running inference: $e');
      _isBusy = false;
      return null;
    }
  }

  List<double> _softmax(List<double> logits) {
    double maxLogit = logits.reduce((curr, next) => curr > next ? curr : next);
    List<double> exps = logits.map((e) => math.exp(e - maxLogit)).toList();
    double sumExps = exps.reduce((a, b) => a + b);
    return exps.map((e) => e / sumExps).toList();
  }

  List<List<List<List<double>>>> _imageToFloat32List(img.Image image) {
    var input = List.generate(
      1,
      (i) => List.generate(
        224,
        (y) => List.generate(224, (x) => List.filled(3, 0.0)),
      ),
    );

    // ImageNet Mean & Std
    final mean = [0.485, 0.456, 0.406];
    final std = [0.229, 0.224, 0.225];

    for (var y = 0; y < 224; y++) {
      for (var x = 0; x < 224; x++) {
        var pixel = image.getPixel(x, y);

        // Normalize: (val - mean) / std
        input[0][y][x][0] = ((pixel.r / 255.0) - mean[0]) / std[0]; // R
        input[0][y][x][1] = ((pixel.g / 255.0) - mean[1]) / std[1]; // G
        input[0][y][x][2] = ((pixel.b / 255.0) - mean[2]) / std[2]; // B
      }
    }
    return input;
  }

  void close() {
    _interpreter?.close();
  }
}
