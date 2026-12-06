part of './../../../core/helpers/export_manager/export_manager.dart';

class RiwayatWidget extends StatelessWidget {
  const RiwayatWidget({
    super.key,
    required this.riwayatModel,
    required this.index,
    this.onTap,
  });

  final RiwayatModel riwayatModel;
  final int index;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final riwaya = riwayatModel.riwayat![index];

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
          padding: const EdgeInsets.symmetric(
            horizontal: MushafSpacing.md,
            vertical: MushafSpacing.sm + 4,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.emerald.withValues(alpha: 0.14),
                  borderRadius: MushafRadius.borderSm,
                  border: Border.all(color: colors.gold),
                ),
                child: Text(
                  (riwaya.id ?? (index + 1)).toString(),
                  style: MushafTypography.body(
                    color: colors.gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: MushafSpacing.md),
              Expanded(
                child: Text(
                  riwaya.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: MushafTypography.body(
                    color: colors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
