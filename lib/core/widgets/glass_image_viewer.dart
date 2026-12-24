import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hatly/app/config/theme.dart';
import '../utils/localization_helpers.dart';
import 'app_image_view.dart';

/// Opens a full-screen interactive Glass Image Viewer dialog with pinch-to-zoom and pan.
Future<void> showGlassImageViewerDialog({
  required BuildContext context,
  required String imageUrl,
  required String itemName,
  String? category,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black87,
    builder: (dialogContext) {
      return _GlassImageViewerContent(
        imageUrl: imageUrl,
        itemName: itemName,
        category: category,
      );
    },
  );
}

class _GlassImageViewerContent extends StatefulWidget {
  final String imageUrl;
  final String itemName;
  final String? category;

  const _GlassImageViewerContent({
    required this.imageUrl,
    required this.itemName,
    this.category,
  });

  @override
  State<_GlassImageViewerContent> createState() => _GlassImageViewerContentState();
}

class _GlassImageViewerContentState extends State<_GlassImageViewerContent> {
  final TransformationController _transformationController = TransformationController();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.isDark(context)
                ? const Color(0x33101E33)
                : Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.glassBorderOf(context), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.isDark(context)
                    ? Colors.black.withValues(alpha: 0.6)
                    : const Color(0x260F172A),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Header Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.controlFillOf(context),
                    border: Border(
                      bottom: BorderSide(color: AppTheme.controlFillOf(context), width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primaryColor.withValues(alpha: 0.15),
                        ),
                        child: Icon(
                          Icons.image_rounded,
                          color: primaryColor,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.itemName,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppTheme.textPrimaryOf(context),
                              ),
                            ),
                            if (widget.category != null)
                              Text(
                                widget.category!,
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: primaryColor,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _resetZoom,
                        tooltip: l10n.resetZoom,
                        icon: Icon(
                          Icons.restart_alt_rounded,
                          color: AppTheme.textSecondaryOf(context),
                          size: 20,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: l10n.close,
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppTheme.textPrimaryOf(context),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                // Interactive Zoom & Pan Image Area
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.62,
                    minHeight: 220,
                  ),
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Center(
                      child: AppImageView(
                        imageUrl: widget.imageUrl,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                // Bottom Hint
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  color: AppTheme.subtleFillOf(context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.pinch_rounded,
                        size: 14,
                        color: AppTheme.textSecondaryOf(context),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.zoomHint,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            color: AppTheme.textSecondaryOf(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
