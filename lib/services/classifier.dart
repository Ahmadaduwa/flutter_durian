import 'dart:math' as math;
import 'package:flutter/foundation.dart'; // Added for debugPrint
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class Classifier {
  Interpreter? _interpreter;
  List<String>? _labels;

  static const String modelFileName = "assets/model.tflite";
  static const String labelFileName = "assets/labels.txt";

  bool _isBusy = false;

  Classifier();

  Future<void> init() async {
    await _loadModel();
    await _loadLabels();
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset(modelFileName);
      debugPrint('Interpreter loaded successfully');

      // Inspect output tensors
      var inputTensors = _interpreter!.getInputTensors();
      var outputTensors = _interpreter!.getOutputTensors();
      debugPrint('Model Input Tensors: ${inputTensors.length}');
      debugPrint('Model Output Tensors: ${outputTensors.length}');
      for (var i = 0; i < outputTensors.length; i++) {
        debugPrint(
          'Output $i: ${outputTensors[i].shape} type: ${outputTensors[i].type}',
        );
      }
    } catch (e) {
      debugPrint('Error loading model: $e');
    }
  }

  Future<void> _loadLabels() async {
    try {
      final labelData = await rootBundle.loadString(labelFileName);
      _labels = labelData
          .split('\n')
          .where((s) => s.trim().isNotEmpty)
          .toList();
      debugPrint('Labels loaded: ${_labels?.length}');
    } catch (e) {
      debugPrint('Error loading labels: $e');
    }
  }

  Future<Map<String, dynamic>?> predict(img.Image image) async {
    if (_interpreter == null || _labels == null) {
      debugPrint('Interpreter or labels not loaded');
      return null;
    }
    if (_isBusy) return null;
    _isBusy = true;

    try {
      // 1. Preprocess: Resize to 224x224
      img.Image resizedImage = img.copyResize(image, width: 224, height: 224);

      // 2. Convert to Float32 List [1, 224, 224, 3]
      var input = _imageToFloat32List(resizedImage);

      // 3. Prepare Outputs identifying Logits (Rank 2) vs Heatmap (Rank 4)
      var outputTensors = _interpreter!.getOutputTensors();
      Map<int, Object> outputs = {};

      int? logitsIndex;
      int? heatmapIndex;
      List<int>? heatmapShape;

      for (int i = 0; i < outputTensors.length; i++) {
        var shape = outputTensors[i].shape;
        // Logits: [1, num_classes] (Rank 2)
        if (shape.length == 2) {
          logitsIndex = i;
          outputs[i] = List.filled(shape[0] * shape[1], 0.0).reshape(shape);
        }
        // Feature Map: [1, C, H, W] or [1, H, W, C] (Rank 4)
        else if (shape.length == 4) {
          heatmapIndex = i;
          heatmapShape = shape;
          int size = shape.reduce((a, b) => a * b);
          outputs[i] = List.filled(size, 0.0).reshape(shape);
        }
      }

      // Fallback: If only 1 output and rank is unknown/unexpected, assume it's logits if matches labels
      if (logitsIndex == null && outputTensors.length == 1) {
        logitsIndex = 0;
        // Re-allocate if not done
        if (!outputs.containsKey(0)) {
          var shape = outputTensors[0].shape;
          int size = shape.reduce((a, b) => a * b);
          outputs[0] = List.filled(size, 0.0).reshape(shape);
        }
      }

      // 4. Run Inference
      _interpreter!.runForMultipleInputs([input], outputs);

      // 5. Postprocess Probabilities
      List<double> probabilities;
      if (logitsIndex != null && outputs.containsKey(logitsIndex)) {
        // Flatten whatever comes out just in case
        var rawOutput = outputs[logitsIndex];
        if (rawOutput is List && rawOutput.isNotEmpty && rawOutput[0] is List) {
          probabilities = List<double>.from(rawOutput[0]);
        } else {
          probabilities = []; // Process failure
        }
      } else {
        // No logits found? Return null
        _isBusy = false;
        return null;
      }

      var result = _softmax(probabilities);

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

      // 6. Postprocess Heatmap (if available)
      List<List<double>>? heatmapGrid;
      if (heatmapIndex != null && heatmapShape != null) {
        heatmapGrid = _processHeatmapOutput(
          outputs[heatmapIndex],
          heatmapShape,
        );
      }

      _isBusy = false;
      return {
        'label': label,
        'confidence': maxScore,
        'index': maxIndex,
        'heatmap': heatmapGrid,
      };
    } catch (e) {
      debugPrint('Error running inference: $e');
      _isBusy = false;
      return null;
    }
  }

  // Helper to flatten 4D tensor [1, C, H, W] OR [1, H, W, C] into 2D grid [H, W] by averaging C
  List<List<double>>? _processHeatmapOutput(dynamic buffer, List<int> shape) {
    try {
      if (shape.length != 4) return null;

      // Detect layout: NCHW or NHWC
      // Heuristic: Channels usually 2048 (large), spatial 7x7 (small)
      // If C is small (e.g. 3), it might be an image, but here we expect feature maps.

      int dim1 = shape[1];
      int dim2 = shape[2];
      int dim3 = shape[3]; // shape[0] is batch (1)

      int h, w, c;
      bool isNCHW = false;

      // Guessing layout based on dimensions
      if (dim1 > dim2 && dim1 > dim3) {
        // Likely NCHW: [1, 2048, 7, 7]
        c = dim1;
        h = dim2;
        w = dim3;
        isNCHW = true;
      } else {
        // Likely NHWC: [1, 7, 7, 2048]
        h = dim1;
        w = dim2;
        c = dim3;
        isNCHW = false;
      }

      // Initialize 2D grid
      var grid = List.generate(h, (_) => List.filled(w, 0.0));

      // Calculate mean activation per spatial position
      for (int i = 0; i < h; i++) {
        for (int j = 0; j < w; j++) {
          double sum = 0;
          for (int k = 0; k < c; k++) {
            double val;
            if (isNCHW) {
              // buffer[0][k][i][j]
              val = buffer[0][k][i][j];
            } else {
              // buffer[0][i][j][k]
              val = buffer[0][i][j][k];
            }
            // Relu check? Features after relu likely positive, but let's take value.
            // Usually for saliency we care about magnitude or positive activation.
            // Let's just sum.
            sum += val;
          }
          grid[i][j] = sum / c;
        }
      }

      // Normalize grid 0..1
      double minVal = grid.expand((i) => i).reduce(math.min);
      double maxVal = grid.expand((i) => i).reduce(math.max);

      if (maxVal - minVal > 0) {
        for (int i = 0; i < h; i++) {
          for (int j = 0; j < w; j++) {
            grid[i][j] = (grid[i][j] - minVal) / (maxVal - minVal);
          }
        }
      }

      return grid;
    } catch (e) {
      debugPrint("Heatmap processing error: $e");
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
