import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:isked/core/errors/app_errors.dart';

/// Photograph the full schedule; the guide is visual and does not crop pixels.
class ScheduleCameraScreen extends StatefulWidget {
  const ScheduleCameraScreen({super.key});
  @override
  State<ScheduleCameraScreen> createState() => _ScheduleCameraScreenState();
}

class _ScheduleCameraScreenState extends State<ScheduleCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  String? _error;
  bool _capturing = false;
  bool _changingFlash = false;
  Future<void> _cameraWork = Future<void>.value();
  bool _flash = false;
  bool _flashSupported = true;
  bool _active = true;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialize();
  }

  Future<void> _enqueue(Future<void> Function() operation) {
    final work = _cameraWork.then((_) => operation());
    _cameraWork = work.catchError((Object error, StackTrace stack) {
      AppErrors.log('camera lifecycle', error, stack);
    });
    return work;
  }

  Future<void> _initialize() {
    final revision = ++_revision;
    if (mounted) setState(() => _error = null);
    return _enqueue(() => _initializeCamera(revision));
  }

  Future<void> _initializeCamera(int revision) async {
    if (!mounted || !_active || revision != _revision) return;
    CameraController? next;
    try {
      final cameras = await availableCameras();
      if (!mounted || !_active || revision != _revision) return;
      if (cameras.isEmpty)
        throw const AppFailure('No camera found. Choose an image instead.');
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      next = CameraController(
        camera,
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      await next.initialize();
      if (!mounted || !_active || revision != _revision) {
        await next.dispose();
        return;
      }
      _flashSupported = true;
      try {
        await next.setFlashMode(FlashMode.off);
      } catch (_) {
        _flashSupported = false;
      }
      if (!mounted || !_active || revision != _revision) {
        await next.dispose();
        return;
      }
      setState(() {
        _controller = next;
        _flash = false;
      });
    } catch (error, stack) {
      if (next != null) await next.dispose();
      if (!mounted || !_active || revision != _revision) return;
      AppErrors.log('open schedule camera', error, stack);
      setState(() {
        _error =
            error is CameraException &&
                error.code.toLowerCase().contains('access')
            ? 'Camera permission is needed. Enable it in device settings, or choose an image.'
            : AppErrors.message(
                error,
                fallback:
                    'Could not open the camera. Retry or choose an image.',
              );
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_active) {
        _active = true;
        _initialize();
      }
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _active = false;
      _revision++;
      final old = _controller;
      _controller = null;
      if (old != null)
        AppErrors.background(_enqueue(old.dispose), 'release camera');
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _revision++;
    final controller = _controller;
    if (controller != null)
      AppErrors.background(_enqueue(controller.dispose), 'release camera');
    super.dispose();
  }

  Future<void> _capture() async {
    final camera = _controller;
    if (_capturing ||
        _changingFlash ||
        camera == null ||
        !camera.value.isInitialized)
      return;
    setState(() => _capturing = true);
    try {
      String? path;
      await _enqueue(() async {
        if (!_active || !identical(camera, _controller)) return;
        path = (await camera.takePicture()).path;
      });
      if (mounted && _active && identical(camera, _controller) && path != null)
        Navigator.pop(context, path);
    } catch (error, stack) {
      AppErrors.log('take schedule photo', error, stack);
      if (mounted)
        AppErrors.show(
          context,
          error,
          fallback: 'Could not take the photo. Hold steady and try again.',
        );
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _toggleFlash() async {
    final camera = _controller;
    if (camera == null || _capturing || _changingFlash) return;
    final requested = !_flash;
    setState(() => _changingFlash = true);
    try {
      await _enqueue(() async {
        if (!_active || !identical(camera, _controller)) return;
        await camera.setFlashMode(requested ? FlashMode.torch : FlashMode.off);
        if (mounted && _active && identical(camera, _controller))
          setState(() => _flash = requested);
      });
    } catch (error) {
      if (mounted && identical(camera, _controller)) {
        setState(() => _flashSupported = false);
        AppErrors.show(
          context,
          error,
          fallback: 'Flash is unavailable on this camera.',
        );
      }
    } finally {
      if (mounted) setState(() => _changingFlash = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final camera = _controller;
    final ready = camera?.value.isInitialized == true;
    return PopScope(
      canPop: !_capturing,
      child: Scaffold(
        backgroundColor: const Color(0xFF131F33),
        appBar: AppBar(
          backgroundColor: const Color(0xFF131F33),
          foregroundColor: Colors.white,
          title: const Text('Take schedule photo'),
          leading: IconButton(
            tooltip: 'Back',
            onPressed: _capturing ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
          actions: [
            IconButton(
              tooltip: _flash ? 'Turn flash off' : 'Turn flash on',
              onPressed:
                  ready && _flashSupported && !_capturing && !_changingFlash
                  ? _toggleFlash
                  : null,
              icon: Icon(_flash ? Icons.flash_on : Icons.flash_off),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Text(
                  'Keep every day, class, and time inside the photo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: ColoredBox(
                      color: Colors.black,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (ready)
                            Center(child: CameraPreview(camera!))
                          else if (_error == null)
                            const Center(child: CircularProgressIndicator())
                          else
                            Center(
                              child: SingleChildScrollView(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _error!,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: _initialize,
                                        child: const Text('Retry'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text(
                                          'Choose an image instead',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          if (ready)
                            IgnorePointer(
                              child: Center(
                                child: FractionallySizedBox(
                                  widthFactor: 0.88,
                                  heightFactor: 0.70,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.white70,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: FilledButton(
                    onPressed: ready && !_capturing && !_changingFlash
                        ? _capture
                        : null,
                    style: FilledButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: EdgeInsets.zero,
                      backgroundColor: const Color(0xFFFF5A36),
                    ),
                    child: _capturing
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Icon(Icons.camera_alt, size: 32),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
