import 'package:isked/core/errors/app_errors.dart';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:path_provider/path_provider.dart';
import 'package:isked/services/extraction/spatial_text.dart';
import 'package:isked/services/ocr/source_color_sampler.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// On-device OCR with a contrast pass and independently recognized weekday
/// columns. All passes retain coordinates in the original image's space.
class OcrService {
  final TextRecognizer _textRecognizer = TextRecognizer();

  Future<OcrResult> recognizeText(String imagePath) async {
    Directory? scratch;
    ui.Image? image;
    final warnings = <String>[];
    try {
      var result = await _recognize(imagePath);
      // Fancy fonts, colored cards and distant columns benefit from a second
      // pass. A refinement failure must not discard usable original OCR.
      try {
        final codec = await ui.instantiateImageCodec(
          await File(imagePath).readAsBytes(),
        );
        try {
          image = (await codec.getNextFrame()).image;
        } finally {
          codec.dispose();
        }
        scratch = await (await getTemporaryDirectory()).createTemp(
          'isked_ocr_',
        );
        final full = ui.Rect.fromLTWH(
          0,
          0,
          image.width.toDouble(),
          image.height.toDouble(),
        );
        final scale = math.min(2.0, 3000 / math.max(image.width, image.height));
        final enhanced = await _recognizeCrop(
          image,
          full,
          scale,
          scratch,
          'contrast',
        );
        result = _merge(result, enhanced);
        final headers = SpatialText.dayColumns(SpatialText.lines(result));
        if (headers.length >= 2) {
          final spacing = SpatialText.median([
            for (var i = 1; i < headers.length; i++)
              headers[i].box.center.dx - headers[i - 1].box.center.dx,
          ]);
          final top = headers.map((h) => h.box.bottom).reduce(math.max);
          for (var i = 0; i < headers.length; i++) {
            final edges = SpatialText.columnEdges(headers, spacing, i);
            final left = math.max(0.0, edges.left);
            final right = math.min(image.width.toDouble(), edges.right);
            if (right <= left || top >= image.height) continue;
            final region = ui.Rect.fromLTRB(
              left,
              top,
              right,
              image.height.toDouble(),
            );
            try {
              final column = await _recognizeCrop(
                image,
                region,
                math.min(2.5, 1000 / region.width),
                scratch,
                'column_$i',
              );
              result = _merge(result, column);
            } catch (error, stack) {
              AppErrors.log('Refine scan column', error, stack);
              warnings.add(
                'Some day columns could not be reread. Check their entries.',
              );
            }
          }
        }
      } catch (error, stack) {
        AppErrors.log('Refine scan image', error, stack);
        warnings.add(
          'Image refinement was unavailable. Check the original scan results.',
        );
      }
      if (image != null) {
        try {
          result = await SourceColorSampler.attach(result, image);
        } catch (error, stack) {
          AppErrors.log('Read source colors', error, stack);
        }
      }
      return OcrResult(
        fullText: result.fullText,
        blocks: result.blocks,
        isSuccess: result.isSuccess,
        error: result.error,
        warnings: [...result.warnings, ...warnings].toSet().toList(),
      );
    } catch (e, stack) {
      AppErrors.log('Recognize scan image', e, stack);
      return OcrResult(
        fullText: '',
        blocks: [],
        isSuccess: false,
        error: 'Failed to read the image: $e',
      );
    } finally {
      image?.dispose();
      if (scratch != null) {
        try {
          // This directory is created exclusively for this scan.
          await scratch.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  Future<OcrResult> _recognize(
    String path, {
    double scale = 1,
    double? verticalScale,
    ui.Offset origin = ui.Offset.zero,
  }) async {
    final recognized = await _textRecognizer.processImage(
      InputImage.fromFilePath(path),
    );
    ui.Rect mapBox(ui.Rect box) => ui.Rect.fromLTRB(
      box.left / scale + origin.dx,
      box.top / (verticalScale ?? scale) + origin.dy,
      box.right / scale + origin.dx,
      box.bottom / (verticalScale ?? scale) + origin.dy,
    );
    return OcrResult(
      fullText: recognized.text,
      blocks: recognized.blocks
          .map(
            (b) => OcrBlock(
              text: b.text,
              boundingBox: mapBox(b.boundingBox),
              lines: b.lines
                  .map(
                    (l) => OcrLine(
                      text: l.text,
                      boundingBox: mapBox(l.boundingBox),
                      elements: l.elements
                          .map(
                            (e) => OcrElement(
                              text: e.text,
                              boundingBox: mapBox(e.boundingBox),
                            ),
                          )
                          .toList(),
                    ),
                  )
                  .toList(),
            ),
          )
          .toList(),
      isSuccess: recognized.text.trim().isNotEmpty,
      error: recognized.text.trim().isEmpty
          ? 'No text found in the image'
          : null,
    );
  }

  Future<OcrResult> _recognizeCrop(
    ui.Image source,
    ui.Rect region,
    double scale,
    Directory scratch,
    String name,
  ) async {
    final width = math.max(1, (region.width * scale).round());
    final height = math.max(1, (region.height * scale).round());
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final destination = ui.Rect.fromLTWH(
      0,
      0,
      width.toDouble(),
      height.toDouble(),
    );
    canvas.drawRect(
      destination,
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
    canvas.drawImageRect(
      source,
      region,
      destination,
      ui.Paint()
        ..filterQuality = ui.FilterQuality.high
        ..colorFilter = const ui.ColorFilter.matrix([
          0.37375,
          0.73375,
          0.1425,
          0,
          -31.875,
          0.37375,
          0.73375,
          0.1425,
          0,
          -31.875,
          0.37375,
          0.73375,
          0.1425,
          0,
          -31.875,
          0,
          0,
          0,
          1,
          0,
        ]),
    );
    final picture = recorder.endRecording();
    ui.Image? rendered;
    final file = File('${scratch.path}/$name.png');
    try {
      rendered = await picture.toImage(width, height);
      final data = await rendered.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('Could not prepare the scan image');
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      return await _recognize(
        file.path,
        scale: width / region.width,
        verticalScale: height / region.height,
        origin: region.topLeft,
      );
    } finally {
      rendered?.dispose();
      picture.dispose();
    }
  }

  OcrResult _merge(OcrResult base, OcrResult refinement) {
    final incoming = SpatialText.lines(refinement);
    final retained = <OcrBlock>[];
    for (final block in base.blocks) {
      final lines =
          SpatialText.lines(
            OcrResult(fullText: block.text, blocks: [block], isSuccess: true),
          ).where((old) {
            final oldBox = SpatialText.bounds(old.boundingBox);
            if (oldBox == null) return true;
            return !incoming.any((line) {
              final box = SpatialText.bounds(line.boundingBox);
              if (box == null || !box.overlaps(oldBox)) return false;
              final intersection = box.intersect(oldBox);
              final area = math.max(
                box.width * box.height,
                oldBox.width * oldBox.height,
              );
              return area > 0 &&
                  intersection.width * intersection.height / area > 0.6;
            });
          }).toList();
      if (lines.isNotEmpty) {
        retained.add(
          OcrBlock(
            text: lines.map((l) => l.text).join('\n'),
            lines: lines,
            boundingBox: block.boundingBox,
          ),
        );
      }
    }
    retained.addAll(refinement.blocks);
    final text = retained.map((b) => b.text).join('\n');
    return OcrResult(
      fullText: text,
      blocks: retained,
      isSuccess: text.trim().isNotEmpty,
      error: text.trim().isEmpty ? 'No text found in the image' : null,
    );
  }

  Future<void> dispose() => _textRecognizer.close();
}

/// OCR result containing the full text and structured blocks.
class OcrResult {
  final String fullText;
  final List<OcrBlock> blocks;
  final bool isSuccess;
  final String? error;
  final List<String> warnings;

  const OcrResult({
    required this.fullText,
    required this.blocks,
    required this.isSuccess,
    this.error,
    this.warnings = const [],
  });
}

class OcrBlock {
  final String text;
  final List<OcrLine> lines;
  final dynamic boundingBox;

  const OcrBlock({required this.text, required this.lines, this.boundingBox});
}

class OcrLine {
  final String text;
  final dynamic boundingBox;
  final List<OcrElement> elements;
  final int? sourceColor;

  const OcrLine({
    required this.text,
    this.boundingBox,
    this.elements = const [],
    this.sourceColor,
  });
}

class OcrElement {
  final String text;
  final dynamic boundingBox;

  const OcrElement({required this.text, this.boundingBox});
}
