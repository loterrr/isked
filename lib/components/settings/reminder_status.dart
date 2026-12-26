import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:isked/providers/engine_providers.dart';
import 'package:isked/services/notification_service.dart';

final reminderPermissionProvider = FutureProvider(
  (ref) => ref.watch(notificationServiceProvider).permissionStatus(),
);

final reminderDiagnosticsProvider = FutureProvider((ref) {
  ref.watch(allActiveEntriesProvider);
  ref.watch(classRemindersEnabledProvider);
  ref.watch(reminderLeadMinutesProvider);
  ref.watch(nativeSyncErrorProvider);
  return ref.watch(notificationServiceProvider).reminderDiagnostics();
});

class ReminderStatus extends ConsumerStatefulWidget {
  const ReminderStatus({super.key});
  @override
  ConsumerState<ReminderStatus> createState() => _ReminderStatusState();
}

class _ReminderStatusState extends ConsumerState<ReminderStatus>
    with WidgetsBindingObserver {
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(reminderPermissionProvider);
      ref.invalidate(reminderDiagnosticsProvider);
    }
  }

  Future<void> _retry({bool permissions = false, bool alarm = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    await AppErrors.run(context, 'check reminder permissions', () async {
      final service = ref.read(notificationServiceProvider);
      if (permissions) await service.requestPermissions();
      if (alarm) await service.requestAlarmPermission();
      if (!mounted) return;
      ref.invalidate(reminderPermissionProvider);
      ref.invalidate(nativeSyncProvider);
      final entries = await ref.read(allActiveEntriesProvider.future);
      final state = ref
          .read(scheduleEngineProvider)
          .computeState(DateTime.now(), entries);
      await service.syncNotifications(state, entries: entries);
      if (mounted) ref.invalidate(reminderDiagnosticsProvider);
    });
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _test() async {
    if (_busy) return;
    setState(() => _busy = true);
    await AppErrors.run(context, 'schedule test reminder', () async {
      await ref.read(notificationServiceProvider).scheduleTestReminder();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Test scheduled in 10 seconds. System settings may delay delivery.',
            ),
          ),
        );
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(reminderPermissionProvider);
    final diagnostic = ref.watch(reminderDiagnosticsProvider);
    final next = diagnostic.valueOrNull;
    final use24h = ref.watch(use24hProvider);
    final error = ref.watch(nativeSyncErrorProvider);
    final permission = status.valueOrNull;
    final blocked = permission?.enabled == false;
    final approximate = permission?.exact == false;
    final message = status.isLoading
        ? 'Checking permissions…'
        : status.hasError
        ? 'Could not check permissions'
        : blocked
        ? 'Notifications blocked'
        : error != null
        ? 'Reminders need attention'
        : approximate
        ? 'Timing may be delayed'
        : permission?.enabled == true
        ? 'Permissions ready'
        : 'Permission status unavailable';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          dense: true,
          leading: Icon(
            blocked || approximate || error != null || status.hasError
                ? Icons.info_outline
                : Icons.notifications_outlined,
          ),
          title: Text(message, style: const TextStyle(fontSize: 14)),
          subtitle: approximate
              ? const Text('Allow exact alarms for precise timing.')
              : blocked
              ? const Text('Allow notifications in device settings.')
              : null,
          trailing: _busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : TextButton(
                  onPressed: status.isLoading
                      ? null
                      : () => _retry(
                          permissions: blocked,
                          alarm: !blocked && approximate,
                        ),
                  child: Text(blocked || approximate ? 'Allow' : 'Recheck'),
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            diagnostic.isLoading
                ? 'Checking scheduled reminders…'
                : diagnostic.hasError
                ? 'Could not read scheduled reminders.'
                : next?.enabled == false
                ? 'Class reminders are off.'
                : next?.nextAt == null
                ? 'No class reminder scheduled.'
                : 'Next planned: ${next!.title} · ${DateFormat(use24h ? "EEE, MMM d · HH:mm" : "EEE, MMM d · h:mm a").format(next.nextAt!.toLocal())}',
            style: const TextStyle(fontSize: 12),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _busy || permission?.enabled != true ? null : _test,
            icon: const Icon(Icons.notifications_active_outlined, size: 18),
            label: const Text('Test reminder'),
          ),
        ),
      ],
    );
  }
}
