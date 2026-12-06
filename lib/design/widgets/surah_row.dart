import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';

/// List row representing a Surah in the Mushaf index.
class SurahRow extends StatelessWidget {
  const SurahRow({
    super.key,
    required this.number,
    required this.arabicName,
    required this.englishName,
    required this.revelationType,
    this.ayahCount,
    this.onTap,
    this.trailing,
  });

  final int number;
  final String arabicName;
  final String englishName;
  final String revelationType;
  final int? ayahCount;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final subtitle = ayahCount == null
        ? revelationType
        : '$revelationType • $ayahCount Verses';

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: MushafRadius.borderMd,
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: MushafRadius.borderMd,
        child: Padding(
          padding: const EdgeInsets.all(MushafSpacing.md),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.emerald.withValues(alpha: 0.12),
                  borderRadius: MushafRadius.borderSm,
                  border: Border.all(color: colors.gold),
                ),
                child: Text(
                  number.toString(),
                  style: MushafTypography.body(
                    color: colors.gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: MushafSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            englishName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: MushafTypography.body(
                              color: colors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: MushafSpacing.sm),
                        Text(
                          arabicName,
                          textDirection: TextDirection.rtl,
                          style: MushafTypography.quran(
                            color: colors.gold,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: MushafTypography.caption(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: MushafSpacing.sm),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
