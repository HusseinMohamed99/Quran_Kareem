import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';

/// Compact persistent audio bar for Quran recitations, tafsir, and radio.
class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({
    super.key,
    required this.title,
    this.subtitle,
    required this.isPlaying,
    required this.onPlayPause,
    this.onClose,
    this.onTap,
    this.progress,
  });

  final String title;
  final String? subtitle;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback? onClose;
  final VoidCallback? onTap;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: MushafRadius.borderLg,
        side: BorderSide(color: colors.gold),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MushafSpacing.md,
                vertical: MushafSpacing.sm + 4,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.emerald.withValues(alpha: 0.14),
                      borderRadius: MushafRadius.borderSm,
                    ),
                    child: Icon(Icons.graphic_eq_rounded, color: colors.gold),
                  ),
                  const SizedBox(width: MushafSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: MushafTypography.body(
                            color: colors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: MushafTypography.caption(
                              color: colors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onPlayPause,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.gold,
                      foregroundColor: colors.onGold,
                    ),
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    tooltip: isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                  ),
                  if (onClose != null) ...[
                    const SizedBox(width: MushafSpacing.sm),
                    IconButton(
                      onPressed: onClose,
                      icon: Icon(Icons.close_rounded, color: colors.textMuted),
                      tooltip: 'إغلاق',
                    ),
                  ],
                ],
              ),
            ),
            if (progress != null)
              LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                minHeight: 3,
                backgroundColor: colors.border,
                valueColor: AlwaysStoppedAnimation<Color>(colors.gold),
              ),
          ],
        ),
      ),
    );
  }
}
