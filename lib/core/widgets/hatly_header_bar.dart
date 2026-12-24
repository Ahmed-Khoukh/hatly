import 'package:flutter/material.dart';
import '../../app/config/theme.dart';

/// Unified, theme-aware top header bar used across Hatly screens.
class HatlyHeaderBar extends StatelessWidget {
  final String title;
  final Widget? leading;
  final Widget? trailing;

  const HatlyHeaderBar({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final titleStyle = Theme.of(context).textTheme.titleLarge;

    return Container(
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        top: 12,
        bottom: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border(
          bottom: BorderSide(color: AppTheme.glassBorderOf(context), width: 0.6),
        ),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 4),
          ],
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: primaryColor.withValues(alpha: 0.4),
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/hatly_icon.png',
                width: 38,
                height: 38,
                fit: BoxFit.cover,
                cacheWidth: 128,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: titleStyle?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                color: primaryColor,
                letterSpacing: -0.3,
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}
