import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/shift_pattern_engine.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/schedule_providers.dart';

/// Multi-month rotating shift pattern viewer & OJT duty log editor.
class ShiftPatternScreen extends ConsumerStatefulWidget {
  const ShiftPatternScreen({super.key});

  @override
  ConsumerState<ShiftPatternScreen> createState() => _ShiftPatternScreenState();
}

class _ShiftPatternScreenState extends ConsumerState<ShiftPatternScreen> {
  String? _selectedPatternId;

  Future<void> _createFromPreset(ShiftPatternPreset preset) async {
    final today = ShiftPatternEngine.formatYmd(DateTime.now());
    final end = ShiftPatternEngine.addDaysToYmd(today, 90);
    final id = const Uuid().v4();
    await ref.read(shiftPatternDaoProvider).upsertPattern(
          ShiftPatternsCompanion.insert(
            id: id,
            title: preset.title,
            startDate: today,
            endDate: end,
            weekStartsSunday: drift.Value(preset.weekStartsSunday),
            legendJson: jsonEncode(preset.legend.map((e) => e.toJson()).toList()),
            patternJson: jsonEncode(preset.pattern),
            isActive: const drift.Value(true),
          ),
        );
    setState(() => _selectedPatternId = id);
    ref.invalidate(allShiftPatternsProvider);
    ref.invalidate(activeShiftPatternsProvider);
  }

  Future<void> _showDaySheet(ShiftPatternModel model, String ymd) async {
    final resolved = ShiftPatternEngine.resolveShiftForDate(model, ymd);
    final currentAtt = model.attendanceLogs[ymd];
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shift Day · $ymd',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (resolved != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Current: ${resolved.shift.code} · ${resolved.shift.label}',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                const SizedBox(height: 14),
                const Text(
                  'Change Shift',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...model.legend.map(
                      (item) => ActionChip(
                        label: Text('${item.code} · ${item.label}'),
                        onPressed: () async {
                          await ref
                              .read(shiftPatternDaoProvider)
                              .setDayOverride(model.id, ymd, item.code);
                          ref.invalidate(allShiftPatternsProvider);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                    ),
                    if (resolved?.isOverride == true)
                      ActionChip(
                        label: const Text('Reset Default'),
                        onPressed: () async {
                          await ref
                              .read(shiftPatternDaoProvider)
                              .setDayOverride(model.id, ymd, null);
                          ref.invalidate(allShiftPatternsProvider);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Attendance',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['attended', 'absent', 'cancelled'].map((status) {
                    final selected = currentAtt == status;
                    return ChoiceChip(
                      label: Text(
                        status == 'attended'
                            ? 'Present'
                            : status == 'absent'
                                ? 'Absent'
                                : 'Day Off',
                      ),
                      selected: selected,
                      selectedColor: AppColors.tealMint,
                      onSelected: (_) async {
                        await ref.read(shiftPatternDaoProvider).logAttendance(
                              model.id,
                              ymd,
                              selected ? null : status,
                            );
                        ref.invalidate(allShiftPatternsProvider);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final patternsAsync = ref.watch(allShiftPatternsProvider);
    final rows = patternsAsync.valueOrNull ?? const <ShiftPattern>[];
    final models = rows.map(ShiftPatternModel.fromRow).toList();
    final activeModel = models
            .where((m) => m.id == _selectedPatternId)
            .firstOrNull ??
        models.firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Rotating Work Shifts')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Pick a shift preset, then tap any day to change it or mark attendance.',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            const Text(
              'Quick Presets',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ShiftPatternEngine.presets.values.map((preset) {
                return FilledButton.tonalIcon(
                  onPressed: () => _createFromPreset(preset),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(preset.title),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            if (models.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Tap a preset above to generate an interactive multi-month duty calendar.',
                  ),
                ),
              )
            else ...[
              if (models.length > 1)
                Wrap(
                  spacing: 8,
                  children: models.map((m) {
                    return ChoiceChip(
                      label: Text(m.title),
                      selected: activeModel?.id == m.id,
                      onSelected: (_) => setState(() => _selectedPatternId = m.id),
                    );
                  }).toList(),
                ),
              if (activeModel != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                activeModel.title,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Switch(
                              value: activeModel.isActive,
                              onChanged: (v) async {
                                await ref
                                    .read(shiftPatternDaoProvider)
                                    .setActive(activeModel.id, v);
                                ref.invalidate(allShiftPatternsProvider);
                              },
                            ),
                          ],
                        ),
                        Text(
                          '${activeModel.startDate} → ${activeModel.endDate}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _PatternMonthPreview(
                          model: activeModel,
                          onSelectDay: (ymd) => _showDaySheet(activeModel, ymd),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _PatternMonthPreview extends StatelessWidget {
  final ShiftPatternModel model;
  final ValueChanged<String> onSelectDay;

  const _PatternMonthPreview({
    required this.model,
    required this.onSelectDay,
  });

  @override
  Widget build(BuildContext context) {
    final startDt = ShiftPatternEngine.parseYmdUtc(model.startDate);
    if (startDt == null) return const SizedBox.shrink();
    final totalDays =
        (ShiftPatternEngine.calendarDayDiff(model.startDate, model.endDate) + 1)
            .clamp(1, 35);
    final items = List.generate(totalDays, (i) {
      final ymd = ShiftPatternEngine.addDaysToYmd(model.startDate, i);
      final resolved = ShiftPatternEngine.resolveShiftForDate(model, ymd);
      return (ymd, resolved);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tap any day to change its shift or mark attendance:',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 0.9,
          ),
          itemCount: items.length,
          itemBuilder: (_, idx) {
            final ymd = items[idx].$1;
            final resolved = items[idx].$2;
            final dayNum = ymd.split('-').last;
            final att = model.attendanceLogs[ymd];
            return InkWell(
              onTap: () => onSelectDay(ymd),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: resolved?.shift.isOff == false
                      ? AppColors.tealMint.withValues(alpha: 0.2)
                      : AppColors.warmCream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: att == 'attended'
                        ? AppColors.tealMint
                        : att == 'absent'
                            ? AppColors.danger
                            : AppColors.darkOutlineSoft,
                    width: att != null ? 1.8 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dayNum,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      resolved?.shift.code ?? '-',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
