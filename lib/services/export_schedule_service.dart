import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:isked/core/errors/app_errors.dart';

class ExportScheduleService {
  ExportScheduleService._();

  static String _fileName(String? title) {
    final name = (title ?? 'schedule')
        .trim()
        .replaceAll(RegExp(r'[^\w\s\-]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase();
    final safeName = name.isEmpty
        ? 'schedule'
        : name.substring(0, math.min(name.length, 80));
    return '${safeName}_isked_${DateTime.now().millisecondsSinceEpoch}.png';
  }

  static Future<Uint8List> _capture(GlobalKey key) async {
    await WidgetsBinding.instance.endOfFrame;
    final object = key.currentContext?.findRenderObject();
    if (object is! RenderRepaintBoundary ||
        !object.hasSize ||
        object.size.isEmpty) {
      throw const AppFailure('The preview is not ready. Try again.');
    }
    final size = object.size;
    // Keep high resolution without allocating unbounded images for long schedules.
    final ratio = math.min(
      3.0,
      math.min(
        math.sqrt(16000000 / (size.width * size.height)),
        16000 / math.max(size.width, size.height),
      ),
    );
    ui.Image? image;
    try {
      image = await object.toImage(pixelRatio: ratio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null)
        throw const AppFailure('Could not create the schedule image.');
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      image?.dispose();
    }
  }

  static Future<bool> captureAndShareImage(
    GlobalKey boundaryKey, {
    String? scheduleTitle,
    Rect? sharePositionOrigin,
  }) async {
    final bytes = await _capture(boundaryKey);
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/${_fileName(scheduleTitle)}');
    await file.writeAsBytes(bytes, flush: true);
    final result = await Share.shareXFiles(
      [XFile(file.path)],
      text: 'My Class Schedule — Created with iSked',
      subject: 'My iSked Schedule',
      sharePositionOrigin: sharePositionOrigin,
    );
    if (result.status == ShareResultStatus.unavailable) {
      throw const AppFailure('Sharing is unavailable. Use Save PNG instead.');
    }
    return result.status == ShareResultStatus.success;
  }

  /// Native destination chooser handles scoped storage; null means cancelled.
  static Future<String?> downloadScheduleImage(
    GlobalKey boundaryKey, {
    String? scheduleTitle,
  }) async {
    final bytes = await _capture(boundaryKey);
    return FilePicker.saveFile(
      dialogTitle: 'Save schedule image',
      fileName: _fileName(scheduleTitle),
      type: FileType.custom,
      allowedExtensions: ['png'],
      bytes: bytes,
    );
  }
}
