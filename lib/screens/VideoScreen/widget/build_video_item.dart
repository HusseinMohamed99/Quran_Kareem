part of './../../../core/helpers/export_manager/export_manager.dart';

class BuildVideoItem extends StatelessWidget {
  const BuildVideoItem({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.errorMessage,
    required this.onTap,
    required this.onRetry,
    this.playerBuilder,
  });

  final VideoPlayerController? controller;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onTap;
  final VoidCallback onRetry;
  final Widget Function(VideoPlayerController controller)? playerBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final initialized = controller != null && controller!.value.isInitialized;
    final rawRatio = initialized ? controller!.value.aspectRatio : (16 / 9);
    final aspectRatio = rawRatio > 0 ? rawRatio : (16 / 9);

    if (errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(MushafSpacing.md),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: MushafRadius.borderLg,
          border: Border.all(color: colors.border),
        ),
        child: ErrorState(
          title: 'تعذّر تحميل الفيديو',
          message: errorMessage!,
          onRetry: onRetry,
        ),
      );
    }

    if (isLoading || !initialized) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: MushafRadius.borderLg,
            border: Border.all(color: colors.border),
          ),
          child: const LoadingIndicator(message: 'جاري تحميل الفيديو...'),
        ),
      );
    }

    final isPlaying = controller!.value.isPlaying;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: MushafRadius.borderLg,
          border: Border.all(color: colors.gold),
        ),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: Stack(
            alignment: Alignment.center,
            children: [
              playerBuilder != null
                  ? playerBuilder!(controller!)
                  : VideoPlayer(controller!),
              if (!isPlaying)
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colors.background.withValues(alpha: 0.72),
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.gold),
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: colors.gold,
                    size: 34,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
