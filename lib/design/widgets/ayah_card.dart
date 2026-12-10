import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';

/// Card displaying a single Quran ayah with number badge and play/share actions.
class AyahCard extends StatelessWidget {
  const AyahCard({
    super.key,
    required this.ayahNumber,
    required this.text,
    this.fontSize = 22.0,
    this.isPlaying = false,
    this.onPlayTap,
    this.onShareTap,
    this.extraActions,
    this.hideText = false,
    this.onTextTap,
    this.accentColor,
    this.note,
  });

  final int ayahNumber;
  final String text;
  final double fontSize;
  final bool isPlaying;
  final VoidCallback? onPlayTap;
  final VoidCallback? onShareTap;
  final List<Widget>? extraActions;
  final bool hideText;
  final VoidCallback? onTextTap;
  final Color? accentColor;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return Container(
      padding: const EdgeInsets.all(MushafSpacing.md),
      decoration: BoxDecoration(
        color: isPlaying
            ? colors.gold.withValues(alpha: 0.14)
            : colors.card,
        borderRadius: MushafRadius.borderLg,
        border: Border.all(
          color: isPlaying ? colors.gold : (accentColor ?? colors.border),
          width: isPlaying ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: MushafSpacing.sm),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.gold,
                  ),
                  child: Text(
                    ayahNumber.toString(),
                    style: MushafTypography.body(
                      color: colors.onGold,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                if (onPlayTap != null)
                  IconButton(
                    onPressed: onPlayTap,
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: colors.gold,
                    ),
                    tooltip: isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                  ),
                if (onShareTap != null)
                  IconButton(
                    onPressed: onShareTap,
                    icon: Icon(
                      Icons.share_rounded,
                      color: colors.textMuted,
                    ),
                    tooltip: 'مشاركة',
                  ),
                if (extraActions != null) ...extraActions!,
              ],
            ),
          ),
          const SizedBox(height: MushafSpacing.md),
          GestureDetector(
            onTap: onTextTap,
            child: SelectionArea(
              child: Text(
            hideText ? '﴿ ••• ﴾ اضغط لإظهار الآية' : text,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: MushafTypography.quran(
              color: colors.textPrimary,
              fontSize: fontSize,
              height: 1.9,
            ),
              ),
            ),
          ),
          if (note != null && note!.isNotEmpty) ...[
            const SizedBox(height: MushafSpacing.sm),
            Text(
              'ملاحظتي: $note',
              style: MushafTypography.caption(
                color: accentColor ?? colors.gold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
