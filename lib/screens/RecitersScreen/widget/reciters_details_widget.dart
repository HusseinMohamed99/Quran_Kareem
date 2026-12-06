part of './../../../core/helpers/export_manager/export_manager.dart';

class RecitersDetailsWidget extends StatelessWidget {
  const RecitersDetailsWidget({
    super.key,
    required this.recitersModel,
    required this.index,
    required this.number,
    this.isSelected = false,
    this.isPlaying = false,
    this.onTap,
  });

  final RecitersModel recitersModel;
  final int index;
  final int number;
  final bool isSelected;
  final bool isPlaying;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final moshaf = recitersModel.reciters![number].moshaf![index];
    final total = moshaf.surahTotal ?? parseMoshafSurahIds(moshaf).length;

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: MushafRadius.borderMd,
        side: BorderSide(
          color: isSelected ? colors.gold : colors.border,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: MushafRadius.borderMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MushafSpacing.md,
            vertical: MushafSpacing.sm + 4,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.emerald.withValues(alpha: 0.14),
                  borderRadius: MushafRadius.borderSm,
                  border: Border.all(color: colors.gold),
                ),
                child: Text(
                  (moshaf.id ?? (index + 1)).toString(),
                  style: MushafTypography.body(
                    color: colors.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: MushafSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moshaf.name ?? '',
                      style: MushafTypography.body(
                        color: colors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (total > 0)
                      Text(
                        '$total سورة',
                        style: MushafTypography.caption(
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_fill_rounded,
                color: colors.gold,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
