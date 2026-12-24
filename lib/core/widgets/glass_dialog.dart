import 'package:flutter/material.dart';
import '../../app/config/theme.dart';
import '../utils/localization_helpers.dart';

/// Displays a styled glassmorphic confirmation dialog.
Future<bool?> showGlassConfirmationDialog({
  required BuildContext context,
  required String title,
  required String content,
  String? confirmLabel,
  String? cancelLabel,
  Color? confirmColor,
  Color? confirmTextColor,
}) {
  final l10n = context.l10n;
  final effectiveConfirmLabel = confirmLabel ?? l10n.confirm;
  final effectiveCancelLabel = cancelLabel ?? l10n.cancel;
  final primaryColor = Theme.of(context).colorScheme.primary;
  final onPrimary = Theme.of(context).colorScheme.onPrimary;
  final effectiveConfirmColor = confirmColor == AppTheme.errorRed
      ? const Color(0xFFDC2626)
      : (confirmColor ?? primaryColor);
  final effectiveConfirmTextColor = confirmTextColor ??
      (confirmColor != null
          ? (effectiveConfirmColor.computeLuminance() > 0.5
              ? const Color(0xFF0B1120)
              : Colors.white)
          : onPrimary);

  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppTheme.surfaceContainerOf(ctx),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppTheme.glassBorderOf(ctx)),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: AppTheme.textPrimaryOf(ctx),
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(
        content,
        style: TextStyle(
          color: AppTheme.textSecondaryOf(ctx),
          fontSize: 14,
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
          ),
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(
            effectiveCancelLabel,
            style: TextStyle(color: AppTheme.textSecondaryOf(ctx)),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: effectiveConfirmColor,
            foregroundColor: effectiveConfirmTextColor,
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            effectiveConfirmLabel,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}
