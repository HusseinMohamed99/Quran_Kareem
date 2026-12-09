part of '../../../core/helpers/export_manager/export_manager.dart';

class RecitersWidget extends StatelessWidget {
  const RecitersWidget({
    super.key,
    required this.recitersModel,
    required this.index,
    required this.mainCubit,
  });

  final RecitersModel recitersModel;
  final int index;
  final MainCubit mainCubit;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final reciter = recitersModel.reciters![index];
    final isFav = mainCubit.isFavoriteReciter(reciter.id);
    final moshafCount = reciter.moshaf?.length ?? 0;

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: MushafRadius.borderMd,
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        borderRadius: MushafRadius.borderMd,
        onTap: () {
          navigateTo(
            context,
            RecitersDetailsScreen(
              number: index,
              recitersModel: recitersModel,
              mainCubit: mainCubit,
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MushafSpacing.md,
            vertical: MushafSpacing.sm + 4,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.emerald.withValues(alpha: 0.14),
                  borderRadius: MushafRadius.borderSm,
                  border: Border.all(color: colors.gold),
                ),
                child: Text(
                  reciter.letter ?? '',
                  textAlign: TextAlign.center,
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
                    Text(
                      reciter.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MushafTypography.body(
                        color: colors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (moshafCount > 0)
                      Text(
                        '$moshafCount رواية / مصحف',
                        style: MushafTypography.caption(
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.share_rounded,
                  color: colors.textMuted,
                ),
                tooltip: 'مشاركة القارئ',
                onPressed: () async {
                  await SharePlus.instance.share(
                    ShareParams(
                      text: ShareTexts.formatReciter(reciter.name ?? ''),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  isFav ? Icons.star_rounded : Icons.star_border_rounded,
                  color: colors.gold,
                ),
                tooltip: isFav ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                onPressed: () {
                  unawaited(mainCubit.toggleFavoriteReciter(reciter.id));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
