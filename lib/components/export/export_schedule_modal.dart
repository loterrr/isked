import 'package:flutter/material.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/components/export/themed_schedule_poster.dart';
import 'package:isked/services/export_schedule_service.dart';

class ExportScheduleModal extends StatefulWidget {
  final List<ScheduleEntry> entries;
  final String scheduleTitle;
  final bool use24h;
  const ExportScheduleModal({
    super.key,
    required this.entries,
    required this.scheduleTitle,
    this.use24h = false,
  });
  static Future<void> show(
    BuildContext context, {
    required List<ScheduleEntry> entries,
    required String scheduleTitle,
    bool use24h = false,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (_) => ExportScheduleModal(
      entries: entries,
      scheduleTitle: scheduleTitle,
      use24h: use24h,
    ),
  );
  @override
  State<ExportScheduleModal> createState() => _ExportScheduleModalState();
}

class _ExportScheduleModalState extends State<ExportScheduleModal> {
  final _posterKey = GlobalKey();
  bool _busy = false;
  String? _operation;
  Widget _poster() => ThemedSchedulePoster(
    entries: widget.entries,
    scheduleTitle: widget.scheduleTitle,
    use24h: widget.use24h,
  );
  Future<void> _fullScreen() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Schedule preview')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: _PosterViewer(poster: _poster()),
          ),
        ),
      ),
    ),
  );

  Future<void> _export({required bool share}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _operation = share ? 'Sharing…' : 'Saving…';
    });
    try {
      if (share) {
        final box = context.findRenderObject() as RenderBox?;
        await ExportScheduleService.captureAndShareImage(
          _posterKey,
          scheduleTitle: widget.scheduleTitle,
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        );
      } else {
        final path = await ExportScheduleService.downloadScheduleImage(
          _posterKey,
          scheduleTitle: widget.scheduleTitle,
        );
        if (mounted && path != null)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Schedule image saved.')),
          );
      }
    } catch (error, stack) {
      AppErrors.log('export schedule', error, stack);
      if (mounted)
        AppErrors.show(
          context,
          error,
          fallback: 'Could not export the image. Try again.',
        );
    } finally {
      if (mounted)
        setState(() {
          _busy = false;
          _operation = null;
        });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.88,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Export schedule',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: _busy ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Expanded(
                  child: AbsorbPointer(
                    absorbing: _busy,
                    child: _PosterViewer(
                      poster: _poster(),
                      boundaryKey: _posterKey,
                      onFullScreen: _fullScreen,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (_busy) ...[
                  Text(_operation!),
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _busy || widget.entries.isEmpty
                          ? null
                          : () => _export(share: false),
                      icon: const Icon(Icons.save_alt_rounded),
                      label: const Text('Save PNG'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy || widget.entries.isEmpty
                          ? null
                          : () => _export(share: true),
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Share'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

// Transformations stay outside the boundary: exports capture the entire poster.
class _PosterViewer extends StatefulWidget {
  final Widget poster;
  final GlobalKey? boundaryKey;
  final VoidCallback? onFullScreen;
  const _PosterViewer({
    required this.poster,
    this.boundaryKey,
    this.onFullScreen,
  });
  @override
  State<_PosterViewer> createState() => _PosterViewerState();
}

class _PosterViewerState extends State<_PosterViewer> {
  final _transform = TransformationController();
  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        children: [
          TextButton.icon(
            onPressed: () => _transform.value = Matrix4.identity(),
            icon: const Icon(Icons.fit_screen_rounded, size: 18),
            label: const Text('Fit'),
          ),
          if (widget.onFullScreen != null)
            TextButton.icon(
              onPressed: widget.onFullScreen,
              icon: const Icon(Icons.fullscreen_rounded, size: 18),
              label: const Text('Full screen'),
            ),
        ],
      ),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: LayoutBuilder(
              builder: (context, constraints) => InteractiveViewer(
                transformationController: _transform,
                minScale: 1,
                maxScale: 12,
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: RepaintBoundary(
                        key: widget.boundaryKey,
                        child: MediaQuery(
                          data: MediaQuery.of(
                            context,
                          ).copyWith(textScaler: TextScaler.noScaling),
                          child: widget.poster,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
