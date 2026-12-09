import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';
import 'package:shimmer/shimmer.dart';

/// Skeleton shimmer loading that mirrors list/card layouts.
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
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    Widget skeleton = ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(MushafSpacing.md),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: MushafSpacing.sm),
      itemBuilder: (context, index) => Container(
        height: 72,
        padding: const EdgeInsets.all(MushafSpacing.md),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(MushafRadius.md),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.card,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: MushafSpacing.md),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 14, color: colors.card),
                  const SizedBox(height: 10),
                  FractionallySizedBox(
                    widthFactor: 0.55,
                    child: Container(height: 12, color: colors.card),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!reduceMotion) {
      skeleton = Shimmer.fromColors(
        baseColor: colors.surface,
        highlightColor: colors.card,
        child: skeleton,
      );
    }

    return Semantics(
      label: message ?? 'جاري التحميل',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: skeleton),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(bottom: MushafSpacing.md),
              child: Text(
                message!,
                textAlign: TextAlign.center,
                style: MushafTypography.caption(color: colors.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}
