import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_vision/flutter_vision.dart';
import 'tflite_helper.dart';

export 'tflite_helper.dart' show DetectionResult;

class YoloDetector {
  final FlutterVision _visionCoco = FlutterVision();
  final FlutterVision _visionFurniture = FlutterVision();
  bool _initializedCoco = false;
  bool _initializedFurniture = false;

  bool get isReady => _initializedCoco || _initializedFurniture;

  static const _relevantCoco = {
    'backpack', 'umbrella', 'handbag', 'suitcase',
    'bottle', 'cup', 'bowl',
    'laptop', 'mouse', 'remote', 'keyboard', 'cell phone',
    'book', 'clock', 'vase', 'scissors', 'toothbrush',
    'chair', 'couch', 'bed', 'dining table', 'tv',
    'potted plant',
  };

  static const _relevantFurniture = {
    'Bed', 'Cabinet', 'Chair', 'Closet', 'Cupboard',
    'Curtains', 'Dining Table', 'Door', 'Lamp', 'Nightstand',
    'Shelf', 'Sideboard', 'Sofa', 'Table', 'Window',
  };

  Future<void> initialize() async {
    try {
      await _visionCoco.loadYoloModel(
        labels: 'assets/models/labels.txt',
        modelPath: 'assets/models/yolov8n_float16.tflite',
        modelVersion: 'yolov8',
        quantization: false,
        numThreads: 2,
        useGpu: false,
      );
      _initializedCoco = true;
      print('YoloDetector COCO: READY');
    } catch (e) {
      print('YoloDetector COCO FAILED: $e');
    }

    try {
      await _visionFurniture.loadYoloModel(
        labels: 'assets/models/labels_furniture.txt',
        modelPath: 'assets/models/roomrise_model.tflite',
        modelVersion: 'yolov8',
        quantization: false,
        numThreads: 2,
        useGpu: false,
      );
      _initializedFurniture = true;
      print('YoloDetector Furniture: READY');
    } catch (e) {
      print('YoloDetector Furniture FAILED: $e');
    }
  }

  Future<List<DetectionResult>> detectFromBytes(
      List<Uint8List> bytes, int width, int height) async {
    final allResults = <DetectionResult>[];
    int cocoCount = 0;
    int furnitureCount = 0;

    // Deteksi COCO
    if (_initializedCoco) {
      try {
        final results = await _visionCoco.yoloOnFrame(
          bytesList: bytes,
          imageHeight: height,
          imageWidth: width,
          iouThreshold: 0.45,
          confThreshold: 0.30,
          classThreshold: 0.30,
        );
        cocoCount = results.length;
        for (final r in results) {
          final label = r['tag'] as String;
          if (_relevantCoco.contains(label.toLowerCase())) {
            final box = r['box'] as List;
            allResults.add(DetectionResult(
              label: label,
              confidence: (box[4] as double),
              classId: 0,
              boundingBox: Rect.fromLTRB(
                (box[0] as double) / width,
                (box[1] as double) / height,
                (box[2] as double) / width,
                (box[3] as double) / height,
              ),
            ));
          }
        }
      } catch (e) {
        print('COCO detect error: $e');
      }
    }

    // Deteksi Furniture
    if (_initializedFurniture) {
      try {
        final results = await _visionFurniture.yoloOnFrame(
          bytesList: bytes,
          imageHeight: height,
          imageWidth: width,
          iouThreshold: 0.45,
          confThreshold: 0.30,
          classThreshold: 0.30,
        );
        furnitureCount = results.length;
        for (final r in results) {
          final label = r['tag'] as String;
          if (_relevantFurniture.contains(label)) {
            final box = r['box'] as List;
            allResults.add(DetectionResult(
              label: label,
              confidence: (box[4] as double),
              classId: 1,
              boundingBox: Rect.fromLTRB(
                (box[0] as double) / width,
                (box[1] as double) / height,
                (box[2] as double) / width,
                (box[3] as double) / height,
              ),
            ));
          }
        }
      } catch (e) {
        print('Furniture detect error: $e');
      }
    }

    print('COCO raw: $cocoCount, Furniture raw: $furnitureCount, Total: ${allResults.length}');
    return _removeDuplicates(allResults);
  }

  List<DetectionResult> _removeDuplicates(List<DetectionResult> results) {
    if (results.isEmpty) return [];
    results.sort((a, b) => b.confidence.compareTo(a.confidence));

    final kept = <DetectionResult>[];
    final suppressed = List.filled(results.length, false);

    for (int i = 0; i < results.length; i++) {
      if (suppressed[i]) continue;
      kept.add(results[i]);
      for (int j = i + 1; j < results.length; j++) {
        if (suppressed[j]) continue;
        final iou = _calculateIoU(
            results[i].boundingBox, results[j].boundingBox);
        if (iou > 0.5) suppressed[j] = true;
      }
    }
    return kept;
  }

  double _calculateIoU(Rect a, Rect b) {
    final left = a.left > b.left ? a.left : b.left;
    final top = a.top > b.top ? a.top : b.top;
    final right = a.right < b.right ? a.right : b.right;
    final bottom = a.bottom < b.bottom ? a.bottom : b.bottom;

    if (right <= left || bottom <= top) return 0.0;

    final intersection = (right - left) * (bottom - top);
    final union = a.width * a.height + b.width * b.height - intersection;
    return union == 0 ? 0.0 : intersection / union;
  }

  void dispose() {
    _visionCoco.closeYoloModel();
    _visionFurniture.closeYoloModel();
    _initializedCoco = false;
    _initializedFurniture = false;
  }
}