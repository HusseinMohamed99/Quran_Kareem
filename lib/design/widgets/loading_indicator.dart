import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';

/// Centered themed loading indicator with optional label.
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({
    super.key,
    this.message,
    this.size = 32.0,
  });

  final String? message;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(MushafSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator.adaptive(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(colors.gold),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: MushafSpacing.md),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: MushafTypography.caption(color: colors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
