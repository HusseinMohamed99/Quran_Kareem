import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';
import 'package:moshaf_app/design/widgets/gold_button.dart';

/// Error state view with message and Retry action button.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.title,
    this.retryLabel = 'إعادة المحاولة',
  });

  final String message;
  final VoidCallback? onRetry;
  final String? title;
  final String retryLabel;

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
                color: colors.error.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(color: colors.error.withValues(alpha: 0.4)),
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 30,
                color: colors.error,
              ),
            ),
            if (title != null) ...[
              const SizedBox(height: MushafSpacing.md),
              Text(
                title!,
                textAlign: TextAlign.center,
                style: MushafTypography.title(color: colors.textPrimary),
              ),
            ],
            const SizedBox(height: MushafSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: MushafTypography.body(
                color: colors.textMuted,
                fontSize: 14,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: MushafSpacing.md),
              GoldButton(
                label: retryLabel,
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
