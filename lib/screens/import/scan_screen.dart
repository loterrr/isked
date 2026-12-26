import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:isked/core/theme/app_typography.dart';
import 'package:isked/screens/import/schedule_camera_screen.dart';

/// Acquire an image, then adjust it before scanning.
class ScanScreen extends StatefulWidget {
  final bool embedded;
  const ScanScreen({super.key, this.embedded = false});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _busy = false;
  bool get _supportsScan =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _pick(ImageSource source) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final String? imagePath;
      if (source == ImageSource.camera) {
        imagePath = await Navigator.of(context, rootNavigator: true)
            .push<String>(
              MaterialPageRoute(builder: (_) => const ScheduleCameraScreen()),
            );
      } else {
        imagePath = (await _picker.pickImage(
          source: source,
          maxWidth: 3072,
          maxHeight: 3072,
          imageQuality: 100,
        ))?.path;
      }
      if (!mounted) return;
      setState(() => _busy = false);
      if (imagePath == null) return;
      // Only hold the busy latch for acquisition, never for child-route lifetime.
      AppErrors.background(
        context.push<void>('/import/crop', extra: imagePath).then((_) {}),
        'open image adjustment',
      );
    } catch (error, stack) {
      AppErrors.log('Choose schedule image', error, stack);
      if (mounted)
        AppErrors.show(
          context,
          error,
          fallback:
              'Could not access camera or photos. Check permissions and try again.',
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 16,
      title: Text(
        'Scan schedule',
        style: AppTypography.tabTitle(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      automaticallyImplyLeading: false,
      leading: widget.embedded
          ? null
          : IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
              onPressed: _busy
                  ? null
                  : () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/import');
                      }
                    },
            ),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _supportsScan
                ? 'Choose a clear image with all days and times visible.'
                : 'Photo scanning requires Android or iOS. You can add classes manually.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          if (_supportsScan) ...[
            FilledButton.icon(
              onPressed: _busy ? null : () => _pick(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Take photo'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _pick(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose image'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            if (_busy) const LinearProgressIndicator(),
            const Divider(height: 24),
          ],
          TextButton.icon(
            onPressed: _busy ? null : () => context.push('/event/new'),
            icon: const Icon(Icons.edit_calendar_outlined),
            label: const Text('Add class manually'),
          ),
          if (_supportsScan)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Processed on this device. Review results before saving.',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
