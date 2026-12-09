part of '../../../core/helpers/export_manager/export_manager.dart';

class VideosDetailsWidget extends StatelessWidget {
  const VideosDetailsWidget({
    super.key,
    required this.video,
    required this.title,
    required this.isSelected,
    required this.isPlaying,
    required this.onTap,
    required this.onShare,
  });

  final VideosVideos video;
  final String title;
  final bool isSelected;
  final bool isPlaying;
  final VoidCallback onTap;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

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
          padding: const EdgeInsets.all(MushafSpacing.sm + 4),
          child: Row(
            children: [
              _VideoThumbnailBox(
                thumbUrl: video.videoThumbUrl,
                width: 88,
                height: 56,
              ),
              const SizedBox(width: MushafSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: MushafTypography.body(
                        color: colors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isPlaying ? 'جاري التشغيل' : 'اضغط للمشاهدة',
                      style: MushafTypography.caption(
                        color: isSelected ? colors.gold : colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onShare,
                icon: Icon(Icons.share_rounded, color: colors.textMuted),
                tooltip: 'مشاركة',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
