// iSked — Created by Loter. See AUTHORS.md for authorship credit.
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/providers/onboarding_provider.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppErrors.log(
      'Flutter framework',
      details.exception,
      details.stack ?? StackTrace.current,
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppErrors.log('Unhandled asynchronous operation', error, stack);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppErrors.messengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text(
            'An action failed. Try again. If it persists, restart the app.',
          ),
        ),
      );
    });
    WidgetsBinding.instance.scheduleFrame();
    return true;
  };
  await _launchApp();
}

Future<void> _launchApp() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    runApp(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const IskedApp(),
      ),
    );
  } catch (error, stack) {
    AppErrors.log('Load startup preferences', error, stack);
    runApp(const _StartupFailure());
  }
}

class _StartupFailure extends StatefulWidget {
  const _StartupFailure();
  @override
  State<_StartupFailure> createState() => _StartupFailureState();
}

class _StartupFailureState extends State<_StartupFailure> {
  bool _retrying = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load app settings. Please try again.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _retrying
                    ? null
                    : () async {
                        setState(() => _retrying = true);
                        await _launchApp();
                        if (mounted) setState(() => _retrying = false);
                      },
                child: Text(_retrying ? 'Loading…' : 'Retry'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
