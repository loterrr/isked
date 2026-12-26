import 'package:isked/core/errors/app_errors.dart';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:isked/core/theme/app_colors.dart';

/// Interactive Neo-Brutalist Smart Crop & Rotate Screen for schedule images.
class CropScreen extends StatefulWidget {
  final String imagePath;

  const CropScreen({super.key, required this.imagePath});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  ui.Image? _decodedImage;
  bool _isLoading = true;
  String? _loadError;
  int _rotationQuarterTurns = 0; // 0, 1, 2, 3

  // Normalized crop rectangle: 0.0 to 1.0 within image bounds
  Rect _cropRect = const Rect.fromLTWH(0, 0, 1, 1);

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      final file = File(widget.imagePath);
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      late final ui.FrameInfo frame;
      try {
        frame = await codec.getNextFrame();
      } finally {
        codec.dispose();
      }
      if (mounted) {
        setState(() {
          _decodedImage?.dispose();
          _decodedImage = frame.image;
          _isLoading = false;
        });
      } else {
        frame.image.dispose();
      }
    } catch (e, stack) {
      if (mounted) {
        AppErrors.log('Load scan image', e, stack);
        setState(() {
          _isLoading = false;
          _loadError = 'Could not open this image. Choose another photo.';
        });
      }
    }
  }

  @override
  void dispose() {
    _decodedImage?.dispose();
    super.dispose();
  }

  void _rotateClockwise() {
    setState(() {
      _rotationQuarterTurns = (_rotationQuarterTurns + 1) % 4;
      // Reset crop rect when rotating
      _cropRect = const Rect.fromLTWH(0, 0, 1, 1);
    });
  }

  void _resetCrop() {
    setState(() {
      _rotationQuarterTurns = 0;
      _cropRect = const Rect.fromLTWH(0, 0, 1, 1);
    });
  }

  Future<void> _confirmAndCrop() async {
    if (_decodedImage == null || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    ui.Picture? picture;
    ui.Image? croppedImage;
    try {
      if (_rotationQuarterTurns == 0 &&
          _cropRect == const Rect.fromLTWH(0, 0, 1, 1)) {
        AppErrors.background(
          context
              .push<void>('/import/processing', extra: widget.imagePath)
              .then((_) {}),
          'open scan processing',
        );
        return;
      }
      final originalWidth = _decodedImage!.width.toDouble();
      final originalHeight = _decodedImage!.height.toDouble();

      // Determine rotated image dimensions
      final isRotated90or270 =
          _rotationQuarterTurns == 1 || _rotationQuarterTurns == 3;
      final canvasWidth = isRotated90or270 ? originalHeight : originalWidth;
      final canvasHeight = isRotated90or270 ? originalWidth : originalHeight;

      // Crop coordinates in canvas pixel space
      final cropPixelLeft = _cropRect.left * canvasWidth;
      final cropPixelTop = _cropRect.top * canvasHeight;
      final cropPixelWidth = _cropRect.width * canvasWidth;
      final cropPixelHeight = _cropRect.height * canvasHeight;

      final scale = math.min(
        1.0,
        4000 / math.max(cropPixelWidth, cropPixelHeight),
      );
      final outputWidth = math.max(1, (cropPixelWidth * scale).round());
      final outputHeight = math.max(1, (cropPixelHeight * scale).round());

      // Render rotated and cropped image
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, outputWidth.toDouble(), outputHeight.toDouble()),
      );

      // Translate canvas for crop and rotation
      canvas.save();
      canvas.scale(
        outputWidth / cropPixelWidth,
        outputHeight / cropPixelHeight,
      );
      canvas.translate(-cropPixelLeft, -cropPixelTop);

      if (_rotationQuarterTurns != 0) {
        canvas.translate(canvasWidth / 2, canvasHeight / 2);
        canvas.rotate(_rotationQuarterTurns * 3.1415926535897932 / 2);
        canvas.translate(-originalWidth / 2, -originalHeight / 2);
      }

      final paint = Paint()..isAntiAlias = true;
      canvas.drawImage(_decodedImage!, Offset.zero, paint);
      canvas.restore();

      picture = recorder.endRecording();
      croppedImage = await picture.toImage(outputWidth, outputHeight);

      final byteData = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) {
        throw Exception('Failed to encode cropped image');
      }

      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final croppedFile = File(
        '${tempDir.path}/cropped_schedule_$timestamp.png',
      );
      await croppedFile.writeAsBytes(byteData.buffer.asUint8List());

      if (mounted) {
        AppErrors.background(
          context
              .push<void>('/import/processing', extra: croppedFile.path)
              .then((_) {}),
          'open scan processing',
        );
      }
    } catch (e) {
      if (mounted) {
        AppErrors.show(
          context,
          e,
          fallback:
              'Could not crop this image. Try again or choose another photo.',
        );
      }
    } finally {
      croppedImage?.dispose();
      picture?.dispose();
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: _decodedImage == null || !_isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Adjust image'),
          actions: [
            IconButton(
              tooltip: 'Rotate clockwise',
              onPressed: _isLoading || _decodedImage == null
                  ? null
                  : _rotateClockwise,
              icon: const Icon(Icons.rotate_right_rounded),
            ),
            IconButton(
              tooltip: 'Reset to full image',
              onPressed: _isLoading || _decodedImage == null
                  ? null
                  : _resetCrop,
              icon: const Icon(Icons.restart_alt_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  'Drag the corners to crop. Keep all days and times visible.',
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _loadError != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_loadError!, textAlign: TextAlign.center),
                              TextButton(
                                onPressed: () => context.go('/import'),
                                child: const Text('Choose another image'),
                              ),
                            ],
                          ),
                        )
                      : _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: ColoredBox(
                            color: isDark
                                ? Colors.black
                                : const Color(0xFFE8E5DD),
                            child: LayoutBuilder(
                              builder: (context, constraints) =>
                                  _buildInteractiveCropArea(
                                    constraints,
                                    isDark,
                                  ),
                            ),
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isLoading || _decodedImage == null
                        ? null
                        : _confirmAndCrop,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(_isLoading ? 'Preparing…' : 'Scan schedule'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveCropArea(BoxConstraints constraints, bool isDark) {
    if (_decodedImage == null ||
        constraints.maxWidth <= 44 ||
        constraints.maxHeight <= 44)
      return const SizedBox();

    final isRotated90 =
        _rotationQuarterTurns == 1 || _rotationQuarterTurns == 3;
    final imgW = isRotated90
        ? _decodedImage!.height.toDouble()
        : _decodedImage!.width.toDouble();
    final imgH = isRotated90
        ? _decodedImage!.width.toDouble()
        : _decodedImage!.height.toDouble();

    // Scale image to fit within constraints
    final scaleX = (constraints.maxWidth - 44) / imgW;
    final scaleY = (constraints.maxHeight - 44) / imgH;
    final fitScale = scaleX < scaleY ? scaleX : scaleY;

    final displayW = imgW * fitScale;
    final displayH = imgH * fitScale;

    final offsetX = (constraints.maxWidth - displayW) / 2;
    final offsetY = (constraints.maxHeight - displayH) / 2;

    return Stack(
      children: [
        // Rotated Image Render
        Positioned(
          left: offsetX,
          top: offsetY,
          width: displayW,
          height: displayH,
          child: RotatedBox(
            quarterTurns: _rotationQuarterTurns,
            child: RawImage(image: _decodedImage, fit: BoxFit.fill),
          ),
        ),

        // Semi-transparent overlay with crop cut-out
        Positioned(
          left: offsetX,
          top: offsetY,
          width: displayW,
          height: displayH,
          child: CustomPaint(
            painter: _CropOverlayPainter(
              cropRect: _cropRect,
              borderColor: AppColors.brightYellow,
              handleColor: AppColors.coralOrange,
            ),
          ),
        ),

        // Interactive Drag Handles (Corners and Edges)
        Positioned(
          left: offsetX + (_cropRect.left * displayW),
          top: offsetY + (_cropRect.top * displayH),
          width: _cropRect.width * displayW,
          height: _cropRect.height * displayH,
          child: GestureDetector(
            onPanUpdate: (details) {
              final deltaX = details.delta.dx / displayW;
              final deltaY = details.delta.dy / displayH;

              setState(() {
                double newL = (_cropRect.left + deltaX).clamp(
                  0.0,
                  1.0 - _cropRect.width,
                );
                double newT = (_cropRect.top + deltaY).clamp(
                  0.0,
                  1.0 - _cropRect.height,
                );
                _cropRect = Rect.fromLTWH(
                  newL,
                  newT,
                  _cropRect.width,
                  _cropRect.height,
                );
              });
            },
            child: Container(color: Colors.transparent),
          ),
        ),

        // Top-Left Corner Handle
        _buildCornerHandle(
          left: offsetX + (_cropRect.left * displayW) - 22,
          top: offsetY + (_cropRect.top * displayH) - 22,
          onDrag: (dx, dy) {
            final deltaX = dx / displayW;
            final deltaY = dy / displayH;
            setState(() {
              double newL = (_cropRect.left + deltaX).clamp(
                0.0,
                _cropRect.right - 0.15,
              );
              double newT = (_cropRect.top + deltaY).clamp(
                0.0,
                _cropRect.bottom - 0.15,
              );
              _cropRect = Rect.fromLTRB(
                newL,
                newT,
                _cropRect.right,
                _cropRect.bottom,
              );
            });
          },
        ),

        // Bottom-Right Corner Handle
        _buildCornerHandle(
          left: offsetX + (_cropRect.right * displayW) - 22,
          top: offsetY + (_cropRect.bottom * displayH) - 22,
          onDrag: (dx, dy) {
            final deltaX = dx / displayW;
            final deltaY = dy / displayH;
            setState(() {
              double newR = (_cropRect.right + deltaX).clamp(
                _cropRect.left + 0.15,
                1.0,
              );
              double newB = (_cropRect.bottom + deltaY).clamp(
                _cropRect.top + 0.15,
                1.0,
              );
              _cropRect = Rect.fromLTRB(
                _cropRect.left,
                _cropRect.top,
                newR,
                newB,
              );
            });
          },
        ),
      ],
    );
  }

  Widget _buildCornerHandle({
    required double left,
    required double top,
    required void Function(double dx, double dy) onDrag,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onPanUpdate: (details) => onDrag(details.delta.dx, details.delta.dy),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.coralOrange,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CropOverlayPainter extends CustomPainter {
  final Rect cropRect;
  final Color borderColor;
  final Color handleColor;

  _CropOverlayPainter({
    required this.cropRect,
    required this.borderColor,
    required this.handleColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cropPixelRect = Rect.fromLTWH(
      cropRect.left * size.width,
      cropRect.top * size.height,
      cropRect.width * size.width,
      cropRect.height * size.height,
    );

    // Dim area outside crop rectangle
    final dimPaint = Paint()..color = Colors.black.withValues(alpha: 0.55);
    canvas.drawPath(
      Path()
        ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
        ..addRect(cropPixelRect)
        ..fillType = PathFillType.evenOdd,
      dimPaint,
    );

    // Draw crop border
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRect(cropPixelRect, borderPaint);

    // Draw rule-of-thirds grid guides
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final thirdW = cropPixelRect.width / 3;
    final thirdH = cropPixelRect.height / 3;

    canvas.drawLine(
      Offset(cropPixelRect.left + thirdW, cropPixelRect.top),
      Offset(cropPixelRect.left + thirdW, cropPixelRect.bottom),
      gridPaint,
    );
    canvas.drawLine(
      Offset(cropPixelRect.left + thirdW * 2, cropPixelRect.top),
      Offset(cropPixelRect.left + thirdW * 2, cropPixelRect.bottom),
      gridPaint,
    );
    canvas.drawLine(
      Offset(cropPixelRect.left, cropPixelRect.top + thirdH),
      Offset(cropPixelRect.right, cropPixelRect.top + thirdH),
      gridPaint,
    );
    canvas.drawLine(
      Offset(cropPixelRect.left, cropPixelRect.top + thirdH * 2),
      Offset(cropPixelRect.right, cropPixelRect.top + thirdH * 2),
      gridPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter oldDelegate) {
    return oldDelegate.cropRect != cropRect ||
        oldDelegate.borderColor != borderColor;
  }
}
