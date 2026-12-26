import 'package:isked/providers/engine_providers.dart';
import 'package:isked/components/settings/reminder_status.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' as drift;
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_typography.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/components/settings/backup_restore_dialogs.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _saving = false;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final themeMode = ref.watch(themeModeProvider);
    final use24h = ref.watch(use24hProvider);
    final gpaScale = ref.watch(gpaScaleTypeProvider);
    final reminders = ref.watch(classRemindersEnabledProvider);
    final lead = ref.watch(reminderLeadMinutesProvider);
    final digest = ref.watch(dailyDigestEnabledProvider);
    final widgetError = ref.watch(widgetSyncErrorProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Text(
          'Settings',
          style: AppTypography.tabTitle(color: textColor),
        ),
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          children: [
            if (_saving) const LinearProgressIndicator(),
            _group(context, 'Display & Grades', [
              _choice<String>(
                context,
                title: 'Theme',
                value: themeMode,
                label: switch (themeMode) {
                  'dark' => 'Dark',
                  'system' => 'System',
                  _ => 'Light',
                },
                options: const [
                  ('light', 'Light'),
                  ('dark', 'Dark'),
                  ('system', 'System'),
                ],
                onSelected: (value) =>
                    _updatePreferences(context, ref, themeMode: value),
              ),
              _toggle(
                context,
                title: '24-hour time',
                value: use24h,
                onChanged: (value) => _updatePreferences(
                  context,
                  ref,
                  timeFormat: value ? '24h' : '12h',
                ),
              ),
              _choice<String>(
                context,
                title: 'Grading scale',
                value: gpaScale,
                label: switch (gpaScale) {
                  'us' => 'US 4.0',
                  'percentage' => '100%',
                  _ => '1.0–5.0',
                },
                options: const [
                  ('philippine', '1.0–5.0'),
                  ('us', 'US 4.0'),
                  ('percentage', '100%'),
                ],
                onSelected: (value) => _save(
                  context,
                  () => ref.read(gpaScaleTypeProvider.notifier).setScale(value),
                ),
              ),
            ]),
            if (!kIsWeb) ...[
              _group(context, 'Reminders', [
                const ReminderStatus(),
                _toggle(
                  context,
                  title: 'Class reminders',
                  value: reminders,
                  onChanged: (value) => _save(
                    context,
                    () => ref
                        .read(classRemindersEnabledProvider.notifier)
                        .setEnabled(value),
                  ),
                ),
                if (reminders)
                  _choice<int>(
                    context,
                    title: 'Remind me',
                    value: lead,
                    label: '$lead min before',
                    options: [
                      for (final minutes in [5, 10, 15, 30, 60])
                        (minutes, '$minutes min before'),
                    ],
                    onSelected: (value) => _save(
                      context,
                      () => ref
                          .read(reminderLeadMinutesProvider.notifier)
                          .setMinutes(value),
                    ),
                  ),
                _toggle(
                  context,
                  title: 'Daily summary',
                  subtitle: '7:30 AM',
                  value: digest,
                  onChanged: (value) => _save(
                    context,
                    () => ref
                        .read(dailyDigestEnabledProvider.notifier)
                        .setEnabled(value),
                  ),
                ),
              ]),
            ],
            _group(context, 'Backup & Transfer', [
              _action(
                context,
                title: 'Schedules',
                onTap: () => context.push('/schedules/manage'),
              ),
              if (!kIsWeb) ...[
                _action(
                  context,
                  title: 'Save Backup File',
                  subtitle:
                      'Save a password-protected copy (.isked) to move to another device',
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => const ExportBackupDialog(),
                  ),
                ),
                _action(
                  context,
                  title: 'Restore from Backup',
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => const RestoreBackupDialog(),
                  ),
                ),
              ],
            ]),
            if (!kIsWeb && widgetError != null)
              ListTile(
                dense: true,
                title: Text(widgetError, style: const TextStyle(fontSize: 13)),
                trailing: TextButton(
                  onPressed: () => ref.invalidate(nativeSyncProvider),
                  child: const Text('Retry'),
                ),
              ),
            Text(
              'iSked 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: mutedColor),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updatePreferences(
    BuildContext context,
    WidgetRef ref, {
    String? themeMode,
    String? timeFormat,
  }) => _save(context, () async {
    final preferences = await ref.read(preferencesProvider.future);
    await ref
        .read(preferencesDaoProvider)
        .updatePreferences(
          UserPreferencesCompanion(
            id: drift.Value(preferences.id),
            themeMode: themeMode == null
                ? const drift.Value.absent()
                : drift.Value(themeMode),
            timeFormat: timeFormat == null
                ? const drift.Value.absent()
                : drift.Value(timeFormat),
          ),
        );
  });

  Future<void> _save(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await action();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _group(BuildContext context, String title, List<Widget> children) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.border;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 6),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
              ),
            ),
          ),
          Material(
            color: isDark ? AppColors.surfaceDark : AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: border),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle(
    BuildContext context, {
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => SwitchListTile.adaptive(
    title: Text(title, style: const TextStyle(fontSize: 15)),
    subtitle: subtitle == null
        ? null
        : Text(subtitle, style: const TextStyle(fontSize: 12)),
    value: value,
    onChanged: onChanged,
    dense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
    activeThumbColor: AppColors.primary,
  );

  Widget _choice<T>(
    BuildContext context, {
    required String title,
    required T value,
    required String label,
    required List<(T, String)> options,
    required ValueChanged<T> onSelected,
  }) => PopupMenuButton<T>(
    initialValue: value,
    onSelected: onSelected,
    itemBuilder: (_) => [
      for (final option in options)
        PopupMenuItem<T>(value: option.$1, child: Text(option.$2)),
    ],
    child: ListTile(
      title: Text(title, style: const TextStyle(fontSize: 15)),
      dense: true,
      minTileHeight: 52,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const Icon(Icons.expand_more, size: 20),
        ],
      ),
    ),
  );

  Widget _action(
    BuildContext context, {
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) => ListTile(
    title: Text(title, style: const TextStyle(fontSize: 15)),
    subtitle: subtitle == null
        ? null
        : Text(subtitle, style: const TextStyle(fontSize: 12)),
    trailing: const Icon(Icons.chevron_right, size: 20),
    onTap: onTap,
    dense: true,
    minTileHeight: 52,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
  );
}
