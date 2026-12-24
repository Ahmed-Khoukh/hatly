import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/config/theme.dart';
import '../services/app_update_service.dart';
import '../utils/localization_helpers.dart';

/// Shows an in-app update dialog that downloads the ABI-matched APK and
/// launches Android's package installer.
Future<void> showAppUpdateDialog(
  BuildContext context,
  AppUpdateInfo info,
) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _AppUpdateDialog(info: info),
  );
}

class _AppUpdateDialog extends ConsumerStatefulWidget {
  final AppUpdateInfo info;

  const _AppUpdateDialog({required this.info});

  @override
  ConsumerState<_AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends ConsumerState<_AppUpdateDialog> {
  bool _isDownloading = false;
  double? _progress;
  String? _downloadedPath;
  String? _inlineMessage;
  bool _isError = false;

  Future<void> _onUpdatePressed() async {
    final l10n = context.l10n;
    final updater = ref.read(appUpdateServiceProvider);

    setState(() {
      _inlineMessage = null;
      _isError = false;
    });

    try {
      String path = _downloadedPath ?? '';
      if (path.isEmpty) {
        setState(() {
          _isDownloading = true;
          _progress = 0;
        });
        path = await updater.downloadApk(
          widget.info,
          onProgress: (p) {
            if (mounted) {
              setState(() => _progress = p);
            }
          },
        );
        if (!mounted) return;
        setState(() {
          _downloadedPath = path;
          _isDownloading = false;
        });
      }

      final result = await updater.installApk(path);
      if (!mounted) return;

      if (result == 'needs_permission') {
        setState(() {
          _inlineMessage = l10n.updateInstallPermissionHint;
          _isError = false;
        });
      } else {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _inlineMessage = l10n.updateDownloadFailed;
        _isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textSecondary = AppTheme.textSecondaryOf(context);
    final percent = _progress != null ? (_progress! * 100).round() : null;

    return PopScope(
      canPop: !_isDownloading,
      child: AlertDialog(
        backgroundColor: AppTheme.surfaceContainerOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppTheme.glassBorderOf(context)),
        ),
        title: Row(
          children: [
            Icon(Icons.system_update_rounded, color: primaryColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.updateAvailableTitle,
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  l10n.updateVersionSummary(
                    widget.info.currentVersion,
                    widget.info.latestVersion,
                  ),
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            if (widget.info.releaseNotes.isNotEmpty) ...[
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: SingleChildScrollView(
                  child: Text(
                    widget.info.releaseNotes
                        .replaceAll(RegExp(r'[#*`]+'), '')
                        .trim(),
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
            if (_isDownloading) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 7,
                  backgroundColor: AppTheme.controlFillOf(context),
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                percent != null
                    ? l10n.downloadingUpdate(percent)
                    : l10n.downloadingUpdateIndeterminate,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (_inlineMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _inlineMessage!,
                style: TextStyle(
                  color: _isError ? AppTheme.errorRedOf(context) : primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isDownloading ? null : () => Navigator.of(context).pop(),
            child: Text(
              l10n.updateLater,
              style: TextStyle(color: textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: _isDownloading ? null : _onUpdatePressed,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            child: Text(l10n.updateNow),
          ),
        ],
      ),
    );
  }
}
