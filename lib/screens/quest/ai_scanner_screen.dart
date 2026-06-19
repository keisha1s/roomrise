import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../constants/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/local_streak_service.dart';

enum _State { checkingPerm, init, before, scanning, after, uploading, denied, error }

class AiScannerScreen extends StatefulWidget {
  final int sessionId;
  final int? moodBefore;
  const AiScannerScreen({super.key, required this.sessionId, this.moodBefore});
  @override
  State<AiScannerScreen> createState() => _AiScannerScreenState();
}

class _AiScannerScreenState extends State<AiScannerScreen>
    with WidgetsBindingObserver {
  _State _state = _State.checkingPerm;
  CameraController? _cam;
  File? _beforeImage;
  File? _afterImage;
  Map<String, dynamic>? _beforeResult;
  Map<String, dynamic>? _afterResult;
  int _beforeDetectedCount = 0;
  int _afterDetectedCount = 0;
  int _coinsEarned = 0;
  String _statusMsg = '';

  ObjectDetector? _detector;
  List<DetectedObject> _liveObjects = [];
  bool _isDetecting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initDetector();
    _checkPerm();
  }

  Future<void> _initDetector() async {
    final options = ObjectDetectorOptions(
      mode: DetectionMode.stream,
      classifyObjects: true,
      multipleObjects: true,
    );
    _detector = ObjectDetector(options: options);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cam == null) return;
    if (state == AppLifecycleState.inactive) {
      _cam?.stopImageStream();
    } else if (state == AppLifecycleState.resumed) {
      _startLiveStream();
    }
  }

  Future<void> _checkPerm() async {
    final s = await Permission.camera.status;
    if (s.isGranted) {
      await _initCam();
    } else if (s.isPermanentlyDenied) {
      setState(() => _state = _State.denied);
    } else {
      final r = await Permission.camera.request();
      r.isGranted ? await _initCam() : setState(() => _state = _State.denied);
    }
  }

  Future<void> _initCam() async {
    setState(() => _state = _State.init);
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) { setState(() => _state = _State.error); return; }
      _cam = CameraController(
        cams.first,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );
      await _cam!.initialize();
      if (!mounted) return;
      setState(() => _state = _State.before);
      _startLiveStream();
    } catch (e) {
      setState(() => _state = _State.error);
    }
  }

  void _startLiveStream() {
    _cam?.startImageStream((image) async {
      if (_isDetecting) return;
      _isDetecting = true;
      try {
        final inputImage = _buildInputImage(image);
        if (inputImage == null) return;
        final objects = await _detector?.processImage(inputImage) ?? [];
        if (mounted) setState(() => _liveObjects = objects);
      } catch (_) {} finally {
        _isDetecting = false;
      }
    });
  }

  InputImage? _buildInputImage(CameraImage image) {
    final camera = _cam?.description;
    if (camera == null) return null;

    final rotation = InputImageRotationValue.fromRawValue(
        camera.sensorOrientation);
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  Future<void> _captureImage({required bool isBefore}) async {
    if (_cam == null || !_cam!.value.isInitialized) return;
    try {
      final detectedCount = _liveObjects.length;

      await _cam!.stopImageStream();
      final file = await _cam!.takePicture();
      final imageFile = File(file.path);

      setState(() {
        if (isBefore) {
          _beforeImage = imageFile;
          _beforeDetectedCount = detectedCount;
          _state = _State.uploading;
          _statusMsg = 'Menganalisis foto before...';
        } else {
          _afterImage = imageFile;
          _afterDetectedCount = detectedCount;
          _state = _State.uploading;
          _statusMsg = 'Menganalisis foto after...';
        }
      });

      if (isBefore) {
        await _uploadBefore();
      } else {
        await _uploadAfter();
      }
    } catch (e) {
      setState(() {
        _state = isBefore ? _State.before : _State.after;
        _statusMsg = 'Gagal mengambil foto: $e';
      });
      _startLiveStream();
    }
  }

  Future<void> _uploadBefore() async {
    try {
      final result = await ApiService.uploadBeforeImage(
          widget.sessionId, _beforeImage!);
      print('UPLOAD BEFORE RESPONSE: $result');
      setState(() {
        _beforeResult = result;
        _state = _State.scanning;
        _statusMsg = '';
      });
      _startLiveStream();
    } catch (e) {
      print('UPLOAD BEFORE ERROR: $e');
      setState(() {
        _state = _State.scanning;
        _statusMsg = '';
      });
      _startLiveStream();
    }
  }

  Future<void> _uploadAfter() async {
    try {
      final result = await ApiService.uploadAfterImage(
          widget.sessionId, _afterImage!);
      print('UPLOAD AFTER RESPONSE: $result');
      setState(() {
        _afterResult = result;
        _state = _State.after;
        _statusMsg = '';
      });
      await _processReward();
      _showCompleteDialog();
    } catch (e) {
      print('UPLOAD AFTER ERROR: $e');
      setState(() {
        _state = _State.after;
        _statusMsg = '';
      });
      await _processReward();
      _showCompleteDialog();
    }
  }

  Future<void> _processReward() async {
    final hoardingBefore = _beforeDetectedCount;
    final hoardingAfter = _afterDetectedCount;
    final improvement = hoardingBefore > 0
        ? (((hoardingBefore - hoardingAfter) / hoardingBefore) * 100).clamp(0, 100).round()
        : 0;
    final earned = await LocalStreakService.processQuestReward(improvement);
    setState(() => _coinsEarned = earned);
    print('COINS EARNED: $earned (improvement: $improvement%)');

    final isNewStreakDay = !(await LocalStreakService.isTodayAlreadyMarked());
    final xpEarned = await LocalStreakService.addCompanionXp(improvement, isNewStreakDay);
    print('XP EARNED: $xpEarned');

    if (_beforeImage != null && _afterImage != null) {
      await LocalStreakService.saveQuestSession(
        beforeImage: _beforeImage!,
        afterImage: _afterImage!,
        beforeCount: hoardingBefore,
        afterCount: hoardingAfter,
        improvementPercent: improvement,
        coinsEarned: earned,
        moodBefore: widget.moodBefore,
      );
    }

    final logMessage = improvement >= 50
        ? "Wow, kamu berhasil membersihkan $improvement%! Aku bangga banget sama kamu!"
        : improvement > 0
            ? "Bagus, ada progress $improvement%! Sedikit demi sedikit, lama-lama jadi bukit."
            : "Terima kasih sudah coba beresin kamar hari ini. Yuk lanjutkan besok!";
    await LocalStreakService.addCompanionLog(logMessage);
  }

  Future<void> _completeQuest() async {
    await LocalStreakService.markTodayDone();

    try {
      final result = await ApiService.completeQuest(widget.sessionId);
      print('COMPLETE QUEST RESPONSE: $result');
      if (!mounted) return;
      Navigator.pop(context);
      Navigator.pop(context, true);
    } catch (e) {
      print('COMPLETE QUEST ERROR: $e');
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal complete quest: $e')));
      Navigator.pop(context, true);
    }
  }

  void _showCompleteDialog() {
    final targetItems = _beforeDetectedCount;
    final hoardingBefore = _beforeDetectedCount;
    final hoardingAfter = _afterDetectedCount;
    final improvement = hoardingBefore > 0
        ? (((hoardingBefore - hoardingAfter) / hoardingBefore) * 100).clamp(0, 100).round()
        : 0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(
                  color: AppColors.success, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 48)),
            const SizedBox(height: 16),
            const Text("Ruangan Bersih!",
                style: TextStyle(fontFamily: "Poppins", fontSize: 22,
                    fontWeight: FontWeight.w700, color: AppColors.primary)),
            const SizedBox(height: 8),
            Text("Kamu berhasil membereskan $targetItems barang!",
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: "Poppins", fontSize: 14,
                    color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: Column(children: [
                const Text("Before", style: TextStyle(fontFamily: "Poppins",
                    fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                if (_beforeImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(_beforeImage!, height: 80,
                        width: double.infinity, fit: BoxFit.cover)),
                Text("Terdeteksi: $hoardingBefore",
                    style: const TextStyle(fontFamily: "Poppins",
                        fontSize: 11, color: AppColors.error)),
              ])),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(child: Column(children: [
                const Text("After", style: TextStyle(fontFamily: "Poppins",
                    fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                if (_afterImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(_afterImage!, height: 80,
                        width: double.infinity, fit: BoxFit.cover)),
                Text("Terdeteksi: $hoardingAfter",
                    style: const TextStyle(fontFamily: "Poppins",
                        fontSize: 11, color: AppColors.success)),
              ])),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.trending_up_rounded,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text("Improvement: $improvement%",
                      style: const TextStyle(fontFamily: "Poppins",
                          fontSize: 14, fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                ]),
                if (_coinsEarned > 0) ...[
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: AppColors.accent, size: 20),
                    const SizedBox(width: 8),
                    Text("+$_coinsEarned Koin!",
                        style: const TextStyle(fontFamily: "Poppins",
                            fontSize: 14, fontWeight: FontWeight.w700,
                            color: AppColors.accent)),
                  ]),
                ],
              ])),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _completeQuest,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
              child: const Text("Klaim Reward!",
                  style: TextStyle(fontFamily: "Poppins",
                      fontWeight: FontWeight.w600,
                      color: Colors.white, fontSize: 16))),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cam?.stopImageStream();
    _cam?.dispose();
    _detector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text(
        _state == _State.before ? "Foto Before"
            : _state == _State.scanning ? "Beresin Kamar!"
            : _state == _State.after ? "Foto After"
            : "AI Room Scanner",
        style: const TextStyle(fontFamily: "Poppins",
            color: Colors.white, fontSize: 16,
            fontWeight: FontWeight.w600)),
    ),
    body: _buildBody(),
  );

  Widget _buildBody() {
    switch (_state) {
      case _State.checkingPerm:
      case _State.init:
        return _buildLoading("Memuat kamera...");
      case _State.uploading:
        return _buildLoading(_statusMsg);
      case _State.denied:
        return _buildDenied();
      case _State.error:
        return _buildError();
      case _State.before:
      case _State.after:
        return _buildCamera(isBefore: _state == _State.before);
      case _State.scanning:
        return _buildScanning();
    }
  }

  Widget _buildCamera({required bool isBefore}) {
    if (_cam == null || !_cam!.value.isInitialized) {
      return _buildLoading("Memuat kamera...");
    }
    return Stack(children: [
      Positioned.fill(child: CameraPreview(_cam!)),

      if (_liveObjects.isNotEmpty)
        Positioned.fill(
          child: CustomPaint(
            painter: _LiveDetectionPainter(
              objects: _liveObjects,
              previewSize: _cam!.value.previewSize!,
            ),
          ),
        ),

      Positioned(top: 0, left: 0, right: 0,
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16)),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(isBefore ? Icons.photo_camera_rounded : Icons.check_circle_rounded,
                  color: isBefore ? AppColors.warning : AppColors.success, size: 20),
              const SizedBox(width: 8),
              Text(
                isBefore ? "Foto BEFORE - kondisi sekarang"
                    : "Foto AFTER - setelah dibereskan",
                style: const TextStyle(fontFamily: "Poppins",
                    color: Colors.white, fontSize: 13,
                    fontWeight: FontWeight.w500)),
            ]),
            const SizedBox(height: 6),
            Text("${_liveObjects.length} objek terdeteksi (live)",
                style: const TextStyle(fontFamily: "Poppins",
                    color: Colors.white60, fontSize: 11)),
          ]),
        )),

      Positioned(bottom: 40, left: 0, right: 0,
        child: Center(
          child: GestureDetector(
            onTap: () => _captureImage(isBefore: isBefore),
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isBefore ? AppColors.warning : AppColors.success,
                boxShadow: [BoxShadow(
                    color: (isBefore ? AppColors.warning : AppColors.success)
                        .withValues(alpha: 0.4),
                    blurRadius: 20, spreadRadius: 4)]),
              child: Icon(
                isBefore ? Icons.camera_alt_rounded : Icons.done_rounded,
                color: Colors.white, size: 36)),
          ),
        )),
    ]);
  }

  Widget _buildScanning() {
    final targetItems = _beforeDetectedCount;
    final hoardingBefore = _beforeDetectedCount;
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (_beforeImage != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(_beforeImage!, height: 200,
                width: double.infinity, fit: BoxFit.cover))
              .animate().fadeIn().slideY(begin: 0.2),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10)]),
          child: Column(children: [
            const Icon(Icons.inventory_2_rounded,
                color: AppColors.primary, size: 40),
            const SizedBox(height: 12),
            Text("$targetItems Barang Terdeteksi",
                style: const TextStyle(fontFamily: "Poppins",
                    fontSize: 22, fontWeight: FontWeight.w700,
                    color: AppColors.primary)),
            const SizedBox(height: 4),
            Text("Hoarding Index: $hoardingBefore",
                style: const TextStyle(fontFamily: "Poppins",
                    fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            const Text("Sekarang beresin kamarmu!",
                style: TextStyle(fontFamily: "Poppins",
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text("Setelah selesai, ambil foto after untuk validasi",
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: "Poppins",
                    fontSize: 12, color: AppColors.textSecondary)),
          ]),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () => setState(() => _state = _State.after),
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16))),
          icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
          label: const Text("Sudah Beres! Foto After",
              style: TextStyle(fontFamily: "Poppins",
                  fontWeight: FontWeight.w600,
                  color: Colors.white, fontSize: 16))),
      ]),
    );
  }

  Widget _buildLoading(String msg) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const CircularProgressIndicator(color: AppColors.primary),
      const SizedBox(height: 16),
      Text(msg, style: const TextStyle(
          fontFamily: "Poppins", color: Colors.white)),
    ]),
  );

  Widget _buildDenied() => Container(
    color: AppColors.background,
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.camera_alt_rounded, size: 80, color: AppColors.primary),
      const SizedBox(height: 24),
      const Text("Akses Kamera Diperlukan",
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: "Poppins", fontSize: 22,
              fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      const Text("Fitur pemindai AI membutuhkan akses kamera.",
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: "Poppins", fontSize: 14,
              color: AppColors.textSecondary)),
      const SizedBox(height: 32),
      ElevatedButton.icon(
        onPressed: () async {
          await openAppSettings();
          await Future.delayed(const Duration(seconds: 1));
          _checkPerm();
        },
        style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16))),
        icon: const Icon(Icons.settings_rounded, color: Colors.white),
        label: const Text("Buka Pengaturan HP",
            style: TextStyle(fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                color: Colors.white, fontSize: 16))),
      const SizedBox(height: 12),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text("Kembali",
            style: TextStyle(fontFamily: "Poppins",
                color: AppColors.textSecondary))),
    ]),
  );

  Widget _buildError() => Container(
    color: AppColors.background,
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.warning_amber_rounded,
          size: 64, color: AppColors.warning),
      const SizedBox(height: 16),
      const Text("Kamera Tidak Tersedia",
          style: TextStyle(fontFamily: "Poppins",
              fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 24),
      ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Kembali")),
    ]),
  );
}

class _LiveDetectionPainter extends CustomPainter {
  final List<DetectedObject> objects;
  final Size previewSize;

  _LiveDetectionPainter({required this.objects, required this.previewSize});

  static const List<Color> _colors = [
    Color(0xFF4CB8B8), Color(0xFF22C55E), Color(0xFFFFD166),
    Color(0xFFEF4444), Color(0xFF8B5CF6), Color(0xFFF97316),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / previewSize.height;
    final scaleY = size.height / previewSize.width;

    for (int i = 0; i < objects.length; i++) {
      final obj = objects[i];
      final color = _colors[i % _colors.length];
      final rect = Rect.fromLTRB(
        obj.boundingBox.left * scaleX,
        obj.boundingBox.top * scaleY,
        obj.boundingBox.right * scaleX,
        obj.boundingBox.bottom * scaleY,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()..color = color.withValues(alpha: 0.15)..style = PaintingStyle.fill);

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()..color = color..strokeWidth = 2.5..style = PaintingStyle.stroke);

      final label = obj.labels.isNotEmpty
          ? "${obj.labels.first.text} ${(obj.labels.first.confidence * 100).toStringAsFixed(0)}%"
          : "Object";

      final tp = TextPainter(
        text: TextSpan(
            text: "  $label  ",
            style: const TextStyle(color: Colors.white, fontSize: 12,
                fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();

      final labelY = rect.top > 22 ? rect.top - 22 : rect.bottom;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(rect.left, labelY, tp.width, 22),
            const Radius.circular(4)),
        Paint()..color = color..style = PaintingStyle.fill);
      tp.paint(canvas, Offset(rect.left, labelY + 2));
    }
  }

  @override
  bool shouldRepaint(_LiveDetectionPainter old) => old.objects != objects;
}