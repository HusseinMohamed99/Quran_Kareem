part of './../../../core/helpers/export_manager/export_manager.dart';

class BuildGridItem extends StatelessWidget {
  const BuildGridItem({
    super.key,
    required this.titleAR,
    required this.titleEN,
    required this.function,
    this.icon = Icons.menu_book_rounded,
  });

  final String titleAR;
  final String titleEN;
  final VoidCallback function;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: MushafRadius.borderXl,
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: function,
        borderRadius: MushafRadius.borderXl,
        child: Container(
          height: 132,
          padding: const EdgeInsets.all(MushafSpacing.md),
          decoration: BoxDecoration(
            borderRadius: MushafRadius.borderXl,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.gold.withValues(alpha: 0.14),
                colors.emerald.withValues(alpha: 0.08),
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                bottom: -6,
                left: -6,
                child: Opacity(
                  opacity: 0.08,
                  child: SvgPicture.asset(
                    Assets.imagesLogo,
                    width: 68,
                    height: 68,
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colors.gold.withValues(alpha: 0.16),
                        borderRadius: MushafRadius.borderSm,
                      ),
                      child: Icon(icon, color: colors.gold, size: 22),
                    ),
                  ),
                  const SizedBox(height: MushafSpacing.sm),
                  Text(
                    titleAR,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MushafTypography.title(color: colors.textPrimary),
                  ),
                  Text(
                    titleEN,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MushafTypography.caption(color: colors.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
