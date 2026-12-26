import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/services/backup_restore_service.dart';

/// Interactive modal for saving a password-protected .isked backup.
class ExportBackupDialog extends ConsumerStatefulWidget {
  const ExportBackupDialog({super.key});

  @override
  ConsumerState<ExportBackupDialog> createState() => _ExportBackupDialogState();
}

class _ExportBackupDialogState extends ConsumerState<ExportBackupDialog> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleExport() async {
    if (_isLoading) return;
    final pass = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    if (pass.isEmpty) {
      setState(
        () => _errorMessage = 'Please enter a password to secure your backup.',
      );
      return;
    }
    if (pass.length < 6) {
      setState(() => _errorMessage = 'Password must be at least 6 characters.');
      return;
    }
    if (pass != confirm) {
      setState(() => _errorMessage = 'Passwords do not match.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final service = ref.read(backupRestoreServiceProvider);
      final filePath = await service.exportEncryptedBackup(pass);
      HapticFeedback.mediumImpact();

      if (mounted) {
        final shared = await service.shareBackupFile(filePath);
        if (!mounted) return;
        if (shared) {
          Navigator.of(context).pop();
        } else {
          setState(() {
            _isLoading = false;
            _errorMessage =
                'Backup created. Sharing was cancelled or unavailable.';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = AppErrors.message(
            e,
            fallback: 'Could not export the backup. Try again.',
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: outlineColor, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.coralOrange.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.coralOrange,
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.coralOrange,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Save Backup File',
                        style: GoogleFonts.fredoka(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      Text(
                        'Password-protected .isked file',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            Text(
              'Save a password-protected copy (.isked) to move to another device.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: mutedColor,
                height: 1.35,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Password Field
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: 'Backup Password',
                hintText: 'Enter at least 6 characters',
                prefixIcon: const Icon(Icons.key_rounded, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Confirm Password Field
            TextField(
              controller: _confirmController,
              obscureText: _obscurePassword,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                prefixIcon: const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: AppColors.danger,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: Text('Cancel', style: TextStyle(color: mutedColor)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleExport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.coralOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Save & Share',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive modal for picking and restoring a password-protected .isked backup.
class RestoreBackupDialog extends ConsumerStatefulWidget {
  const RestoreBackupDialog({super.key});

  @override
  ConsumerState<RestoreBackupDialog> createState() =>
      _RestoreBackupDialogState();
}

class _RestoreBackupDialogState extends ConsumerState<RestoreBackupDialog> {
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _selectedFilePath;
  String? _selectedFileName;
  BackupSummary? _inspectedSummary;
  String? _errorMessage;

  late Future<String?> _recoveryBackup;

  @override
  void initState() {
    super.initState();
    _recoveryBackup = ref
        .read(backupRestoreServiceProvider)
        .latestRecoveryBackup();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.pickFiles(type: FileType.any);
      if (!mounted) return;
      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedFilePath = result.files.single.path;
          _selectedFileName = result.files.single.name;
          _inspectedSummary = null;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _errorMessage = AppErrors.message(
          e,
          fallback: 'Could not select this file. Try again.',
        ),
      );
    }
  }

  Future<void> _inspectBackup() async {
    if (_isLoading) return;
    if (_selectedFilePath == null) {
      setState(
        () => _errorMessage = 'Please select an .isked backup file first.',
      );
      return;
    }
    final pass = _passwordController.text.trim();
    if (pass.isEmpty) {
      setState(() => _errorMessage = 'Please enter the backup password.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final service = ref.read(backupRestoreServiceProvider);
      final summary = await service.inspectBackupFile(_selectedFilePath!, pass);
      if (!mounted) return;
      setState(() {
        _inspectedSummary = summary;
        _isLoading = false;
      });
      HapticFeedback.lightImpact();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = AppErrors.message(
          e,
          fallback: 'Could not read this backup. Try again.',
        );
      });
    }
  }

  Future<void> _handleRestore() async {
    if (_isLoading) return;
    if (_selectedFilePath == null || _inspectedSummary == null) return;
    final pass = _passwordController.text.trim();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final service = ref.read(backupRestoreServiceProvider);
      final recoveryPath = await service.restoreFromBackup(
        _selectedFilePath!,
        pass,
      );
      HapticFeedback.mediumImpact();

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup restored!'),
            backgroundColor: AppColors.tealMint,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = AppErrors.message(
          e,
          fallback: 'Could not restore the backup. Try again.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: outlineColor, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.tealMint.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.tealMint, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.cloud_download_rounded,
                      color: AppColors.tealMint,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Restore from Backup',
                          style: GoogleFonts.fredoka(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        Text(
                          'Restore a password-protected .isked file',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: mutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // File Picker Button
              InkWell(
                onTap: _pickFile,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.deepNavy : AppColors.warmCream,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: outlineColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.file_present_rounded,
                        color: AppColors.tealMint,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedFileName ??
                              'Choose Backup File (.isked)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: _selectedFileName != null
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: textColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.folder_open_rounded, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              FutureBuilder<String?>(
                future: _recoveryBackup,
                builder: (context, snapshot) {
                  final path = snapshot.data;
                  if (path == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        TextButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  setState(() {
                                    _selectedFilePath = path;
                                    _selectedFileName = path
                                        .split(RegExp(r'[\\/]'))
                                        .last;
                                    _inspectedSummary = null;
                                    _errorMessage = null;
                                  });
                                },
                          icon: const Icon(Icons.restore_page_outlined, size: 18),
                          label: const Text('Use recovery snapshot'),
                        ),
                        TextButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () async {
                                  await AppErrors.run(
                                    context,
                                    'share recovery backup',
                                    () async {
                                      await ref
                                          .read(backupRestoreServiceProvider)
                                          .shareBackupFile(path);
                                    },
                                  );
                                },
                          icon: const Icon(Icons.share_outlined, size: 18),
                          label: const Text('Share snapshot'),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Password Input
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Backup Password',
                  hintText: 'Enter backup password',
                  prefixIcon: const Icon(Icons.key_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              // Inspected Summary Card
              if (_inspectedSummary != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.tealMint.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.tealMint, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.verified_user_rounded,
                            color: AppColors.tealMint,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Backup Verified',
                            style: GoogleFonts.fredoka(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.tealMint
                                  : AppColors.deepNavy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Exported: ${DateFormat.yMMMd().add_jm().format(_inspectedSummary!.exportedAt)}',
                        style: TextStyle(fontSize: 12, color: mutedColor),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '• ${_inspectedSummary!.schedulesCount} Schedule(s), ${_inspectedSummary!.classesCount} Classes\n'
                        '• ${_inspectedSummary!.gradesCount} Course Grades, ${_inspectedSummary!.assignmentsCount} Tasks\n'
                        '• ${_inspectedSummary!.studySessionsCount} Study Focus Sessions',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.lg),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text('Cancel', style: TextStyle(color: mutedColor)),
                  ),
                  const SizedBox(width: 8),
                  if (_inspectedSummary == null)
                    ElevatedButton(
                      onPressed: _isLoading ? null : _inspectBackup,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.deepNavy
                            : AppColors.darkOutline,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Inspect Backup'),
                    )
                  else
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleRestore,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.tealMint,
                        foregroundColor: AppColors.deepNavy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.deepNavy,
                              ),
                            )
                          : const Text(
                              'Confirm Restore',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
