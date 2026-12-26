import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Errors with an actionable message safe to display to the user.
class AppFailure implements Exception {
  final String message;
  const AppFailure(this.message);
  @override
  String toString() => message;
}

class AppErrors {
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static void log(String operation, Object error, StackTrace stack) {
    debugPrint('$operation: $error\n$stack');
  }

  static String message(
    Object error, {
    String fallback = 'Could not complete this action. Try again.',
  }) {
    if (error is AppFailure) return error.message;
    if (error is PlatformException) {
      final code = error.code.toLowerCase();
      if (code.contains('permission') ||
          code.contains('denied') ||
          code.contains('restricted')) {
        return 'Permission is required. Check this app’s permissions in device settings.';
      }
    }
    if (error is FormatException)
      return 'The selected data is invalid or damaged.';
    if (error is TimeoutException)
      return 'This action took too long. Try again.';
    return fallback;
  }

  static void show(BuildContext context, Object error, {String? fallback}) {
    final messenger = context.mounted
        ? ScaffoldMessenger.maybeOf(context) ?? messengerKey.currentState
        : messengerKey.currentState;
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          message(
            error,
            fallback: fallback ?? 'Could not complete this action. Try again.',
          ),
        ),
      ),
    );
  }

  /// Success is explicit so failed saves/deletes do not close their forms or
  /// dismiss their rows. Async callbacks may safely ignore the returned future.
  static Future<bool> run(
    BuildContext context,
    String operation,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      return true;
    } catch (error, stack) {
      log(operation, error, stack);
      show(context, error, fallback: 'Could not $operation. Try again.');
      return false;
    }
  }

  /// Observe work intentionally detached from the caller without hiding its
  /// failure or letting it become an unhandled future.
  static void background(
    Future<void> task,
    String operation, {
    bool notify = false,
  }) {
    unawaited(
      task.catchError((Object error, StackTrace stack) {
        log(operation, error, stack);
        if (notify) {
          messengerKey.currentState?.showSnackBar(
            SnackBar(
              content: Text(
                message(error, fallback: 'Could not $operation. Try again.'),
              ),
            ),
          );
        }
      }),
    );
  }
}
