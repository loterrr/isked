import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:isked/services/extraction/spatial_text.dart';
import 'package:isked/services/ocr/ocr_service.dart';

/// Sample the original image, never the grayscale OCR refinement. Colored text
/// and white paper do not count as a reliable card background.
class SourceColorSampler {
  static Future<OcrResult> attach(OcrResult result, ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return result;
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final blocks = result.blocks.map((block) {
      final lines =
          SpatialText.lines(
                OcrResult(
                  fullText: block.text,
                  blocks: [block],
                  isSuccess: true,
                ),
              )
              .map(
                (line) => OcrLine(
                  text: line.text,
                  boundingBox: line.boundingBox,
                  elements: line.elements,
                  sourceColor: _sample(
                    bytes,
                    image.width,
                    image.height,
                    SpatialText.bounds(line.boundingBox),
                  ),
                ),
              )
              .toList();
      return OcrBlock(
        text: lines.map((l) => l.text).join('\n'),
        lines: lines,
        boundingBox: block.boundingBox,
      );
    }).toList();
    return OcrResult(
      fullText: result.fullText,
      blocks: blocks,
      isSuccess: result.isSuccess,
      error: result.error,
      warnings: result.warnings,
    );
  }

  static int? _sample(Uint8List bytes, int width, int height, ui.Rect? box) {
    if (box == null || box.width <= 0 || box.height <= 0) return null;
    final region = box
        .inflate(box.height * 0.75)
        .intersect(ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));
    if (region.isEmpty) return null;
    final buckets = <int, List<int>>{};
    var total = 0;
    for (var row = 0; row < 16; row++) {
      for (var col = 0; col < 24; col++) {
        final x = (region.left + region.width * (col + 0.5) / 24)
            .floor()
            .clamp(0, width - 1)
            .toInt();
        final y = (region.top + region.height * (row + 0.5) / 16)
            .floor()
            .clamp(0, height - 1)
            .toInt();
        final offset = (y * width + x) * 4;
        total++;
        if (bytes[offset + 3] < 200) continue;
        final r = bytes[offset], g = bytes[offset + 1], b = bytes[offset + 2];
        final high = math.max(r, math.max(g, b));
        final low = math.min(r, math.min(g, b));
        if (high < 60 || high - low < 18 || (r > 245 && g > 245 && b > 245))
          continue;
        final key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4);
        final bucket = buckets.putIfAbsent(key, () => [0, 0, 0, 0]);
        bucket[0]++;
        bucket[1] += r;
        bucket[2] += g;
        bucket[3] += b;
      }
    }
    if (buckets.isEmpty) return null;
    final dominant = buckets.values.reduce((a, b) => a[0] >= b[0] ? a : b);
    if (dominant[0] < total * 0.25) return null;
    return 0xFF000000 |
        ((dominant[1] ~/ dominant[0]) << 16) |
        ((dominant[2] ~/ dominant[0]) << 8) |
        (dominant[3] ~/ dominant[0]);
  }
}
