import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';
import 'package:moshaf_app/design/widgets/gold_button.dart';

/// Empty state view with icon, message, and optional action button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.menu_book_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(MushafSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colors.card,
                shape: BoxShape.circle,
                border: Border.all(color: colors.border),
              ),
              child: Icon(icon, size: 30, color: colors.gold),
            ),
            const SizedBox(height: MushafSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: MushafTypography.title(color: colors.textPrimary),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: MushafSpacing.sm),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: MushafTypography.body(
                  color: colors.textMuted,
                  fontSize: 14,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: MushafSpacing.md),
              GoldButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
