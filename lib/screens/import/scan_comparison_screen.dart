import 'dart:io';
import 'package:flutter/material.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/domain/engine/schedule_validation.dart';
import 'package:isked/services/extraction/schedule_parser.dart';

/// Displays the image actually scanned beside the current review entries.
class ScanComparisonScreen extends StatefulWidget {
  final String imagePath;
  final List<ExtractedEvent> events;
  const ScanComparisonScreen({
    super.key,
    required this.imagePath,
    required this.events,
  });
  @override
  State<ScanComparisonScreen> createState() => _ScanComparisonScreenState();
}

class _ScanComparisonScreenState extends State<ScanComparisonScreen> {
  final _transform = TransformationController();
  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = Expanded(
      child: ClipRect(
        child: InteractiveViewer(
          transformationController: _transform,
          minScale: 1,
          maxScale: 10,
          child: SizedBox.expand(
            child: Image.file(
              File(widget.imagePath),
              fit: BoxFit.contain,
              semanticLabel: 'Scanned schedule image',
              errorBuilder: (_, error, stack) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Source image is unavailable. Your extracted classes are still available.',
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final entries = Expanded(
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: widget.events.length,
        separatorBuilder: (_, index) => const Divider(height: 16, thickness: 1),
        itemBuilder: (context, index) {
          final event = widget.events[index];
          final isUncertainName = (event.title == null ||
                  event.title!.trim().isEmpty ||
                  event.title == 'Class' ||
                  event.title == 'Subject') ||
              (event.originalTitle != null &&
                  event.originalTitle != event.title) ||
              event.needsReview ||
              event.confidence < 0.75 ||
              (event.fieldConfidence['title'] != null &&
                  event.fieldConfidence['title']! < 0.75);

          final isUncertainTime =
              ScheduleValidation.timeMinutes(event.startTime) == null ||
                  ScheduleValidation.timeMinutes(event.endTime) == null ||
                  !ScheduleValidation.validInterval(
                    event.startTime,
                    event.endTime,
                  ) ||
                  event.fieldConfidence['inferred'] == 0.0 ||
                  event.fieldConfidence['invalidMeridiem'] == 0.0 ||
                  (event.fieldConfidence['time'] != null &&
                      event.fieldConfidence['time']! < 0.75);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      event.title ?? 'Missing class name',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (isUncertainName || isUncertainTime)
                    const Tooltip(
                      message: 'Check details against photo',
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: Colors.amber,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${event.day ?? 'Missing day'} · ${ScheduleValidation.timeMinutes(event.startTime) == null || ScheduleValidation.timeMinutes(event.endTime) == null ? 'Check times' : TimeUtils.formatTimeRange(event.startTime!, event.endTime!)}',
              ),
              if (event.originalTitle != null &&
                  event.originalTitle != event.title)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'Read as: ${event.originalTitle}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              if (isUncertainName)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '• Verify subject name with original photo',
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              if (isUncertainTime)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '• Verify AM/PM & hours with original photo',
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare scan'),
        actions: [
          IconButton(
            tooltip: 'Fit image',
            icon: const Icon(Icons.fit_screen),
            onPressed: () => _transform.value = Matrix4.identity(),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, constraints) => constraints.maxWidth >= 720
              ? Row(children: [image, const VerticalDivider(width: 1), entries])
              : Column(children: [image, const Divider(height: 1), entries]),
        ),
      ),
    );
  }
}
