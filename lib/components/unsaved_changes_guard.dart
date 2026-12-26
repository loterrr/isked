import 'package:flutter/material.dart';

final _discardDialogs = <NavigatorState>{};

Future<bool> confirmDiscardChanges(BuildContext context) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  if (!_discardDialogs.add(navigator)) return false;
  try {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard unsaved changes?'),
            content: const Text('Your changes have not been saved.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep editing'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  } finally {
    _discardDialogs.remove(navigator);
  }
}

/// Protects system Back. Explicit close controls use the same confirmation.
class UnsavedChangesGuard extends StatefulWidget {
  final bool hasChanges;
  final bool busy;
  final VoidCallback onExit;
  final Widget child;
  const UnsavedChangesGuard({
    super.key,
    required this.hasChanges,
    required this.busy,
    required this.onExit,
    required this.child,
  });
  @override
  State<UnsavedChangesGuard> createState() => _UnsavedChangesGuardState();
}

class _UnsavedChangesGuardState extends State<UnsavedChangesGuard> {
  bool _asking = false;
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !widget.busy && !widget.hasChanges,
    onPopInvokedWithResult: (didPop, result) async {
      if (didPop || widget.busy || _asking) return;
      if (!widget.hasChanges) {
        widget.onExit();
        return;
      }
      _asking = true;
      try {
        if (await confirmDiscardChanges(context) && mounted && !widget.busy) {
          widget.onExit();
        }
      } finally {
        _asking = false;
      }
    },
    child: widget.child,
  );
}
