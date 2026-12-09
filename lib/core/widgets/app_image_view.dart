import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../app/config/theme.dart';

/// Universal image rendering widget supporting Base64 data URIs and HTTP/HTTPS network URLs.
/// Caches decoded Base64 bytes in state so list rebuilds do not re-decode on the UI thread.
class AppImageView extends StatefulWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const AppImageView({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  State<AppImageView> createState() => _AppImageViewState();
}

class _AppImageViewState extends State<AppImageView> {
  Uint8List? _decodedBytes;
  bool _decodeFailed = false;

  @override
  void initState() {
    super.initState();
    _decodeIfNeeded();
  }

  @override
  void didUpdateWidget(covariant AppImageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrl != oldWidget.imageUrl) {
      _decodeIfNeeded();
    }
  }

  void _decodeIfNeeded() {
    _decodedBytes = null;
    _decodeFailed = false;
    if (!widget.imageUrl.startsWith('data:image')) return;

    try {
      final commaIndex = widget.imageUrl.indexOf(',');
      final base64Data = commaIndex != -1
          ? widget.imageUrl.substring(commaIndex + 1)
          : widget.imageUrl;
      _decodedBytes = base64Decode(base64Data);
    } catch (_) {
      _decodeFailed = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cacheW = widget.width != null ? (widget.width! * 2).round() : null;
    Widget imageWidget;

    if (widget.imageUrl.startsWith('data:image')) {
      if (_decodeFailed || _decodedBytes == null) {
        imageWidget = _buildErrorFallback();
      } else {
        imageWidget = Image.memory(
          _decodedBytes!,
          width: widget.width,
          height: widget.height,
          cacheWidth: cacheW,
          fit: widget.fit,
          errorBuilder: (context, error, stackTrace) => _buildErrorFallback(),
        );
      }
    } else {
      imageWidget = Image.network(
        widget.imageUrl,
        width: widget.width,
        height: widget.height,
        cacheWidth: cacheW,
        fit: widget.fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildErrorFallback(),
      );
    }

    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildErrorFallback() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.white.withValues(alpha: 0.05),
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image_rounded,
        size: 18,
        color: AppTheme.textSecondary,
      ),
    );
  }
}
