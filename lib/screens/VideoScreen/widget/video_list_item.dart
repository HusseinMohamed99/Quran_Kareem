part of './../../../core/helpers/export_manager/export_manager.dart';

class VideoListItem extends StatelessWidget {
  const VideoListItem({
    super.key,
    required this.mainCubit,
    required this.index,
  });

  final MainCubit mainCubit;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final group = mainCubit.videosModel!.videos![index];
    final items = group.videosVideos ?? const <VideosVideos>[];
    final thumbUrl = items.isNotEmpty ? items.first.videoThumbUrl : null;

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: MushafRadius.borderMd,
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: () {
          navigateTo(
            context,
            VideoDetailsScreen(
              number: index,
              mainCubit: mainCubit,
            ),
          );
        },
        borderRadius: MushafRadius.borderMd,
        child: Padding(
          padding: const EdgeInsets.all(MushafSpacing.md),
          child: Row(
            children: [
              _VideoThumbnailBox(
                thumbUrl: thumbUrl,
                width: 64,
                height: 48,
              ),
              const SizedBox(width: MushafSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.reciterName ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MushafTypography.body(
                        color: colors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${items.length} فيديو',
                      style: MushafTypography.caption(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.play_circle_fill_rounded,
                color: colors.gold,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoThumbnailBox extends StatelessWidget {
  const _VideoThumbnailBox({
    required this.thumbUrl,
    required this.width,
    required this.height,
  });

  final String? thumbUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final url = thumbUrl?.trim() ?? '';

    Widget fallback() {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colors.emerald.withValues(alpha: 0.14),
          borderRadius: MushafRadius.borderSm,
          border: Border.all(color: colors.border),
        ),
        child: Icon(
          Icons.ondemand_video_rounded,
          color: colors.gold,
        ),
      );
    }

    if (url.isEmpty) return fallback();

    return ClipRRect(
      borderRadius: MushafRadius.borderSm,
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: colors.surface,
            child: const LoadingIndicator(size: 18),
          );
        },
        errorBuilder: (context, error, stackTrace) => fallback(),
      ),
    );
  }
}
