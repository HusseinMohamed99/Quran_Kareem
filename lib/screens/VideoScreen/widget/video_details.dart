part of '../../../core/helpers/export_manager/export_manager.dart';

class VideoDetailsScreen extends StatefulWidget {
  const VideoDetailsScreen({
    super.key,
    required this.number,
    required this.mainCubit,
    this.controllerFactory,
    this.playerBuilder,
  });

  final int number;
  final MainCubit mainCubit;

  /// Optional factory override for unit/widget tests.
  final VideoPlayerController Function(Uri uri)? controllerFactory;

  /// Optional video widget builder override for widget tests.
  final Widget Function(VideoPlayerController controller)? playerBuilder;

  @override
  State<VideoDetailsScreen> createState() => _VideoDetailsScreenState();
}

class _VideoDetailsScreenState extends State<VideoDetailsScreen> {
  VideoPlayerController? _controller;
  int _activeIndex = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<VideosVideos> get _videos {
    final list = widget.mainCubit.videosModel?.videos;
    if (list == null || widget.number < 0 || widget.number >= list.length) {
      return const <VideosVideos>[];
    }
    return list[widget.number].videosVideos ?? const <VideosVideos>[];
  }

  String get _reciterName {
    final list = widget.mainCubit.videosModel?.videos;
    if (list == null || widget.number < 0 || widget.number >= list.length) {
      return 'الفيديوهات';
    }
    return list[widget.number].reciterName ?? 'الفيديوهات';
  }

  @override
  void initState() {
    super.initState();
    if (_videos.isNotEmpty) {
      unawaited(_selectVideo(0, autoPlay: false));
    }
  }

  @override
  void dispose() {
    unawaited(_controller?.dispose());
    super.dispose();
  }

  Future<void> _selectVideo(int index, {bool autoPlay = true}) async {
    if (index < 0 || index >= _videos.length) return;
    final rawUrl = _videos[index].videoUrl?.trim() ?? '';
    final previous = _controller;
    _controller = null;

    setState(() {
      _activeIndex = index;
      _isLoading = true;
      _errorMessage = null;
    });

    await previous?.dispose();

    if (rawUrl.isEmpty) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'رابط الفيديو غير متاح';
      });
      return;
    }

    try {
      final uri = Uri.parse(rawUrl);
      final controller = widget.controllerFactory != null
          ? widget.controllerFactory!(uri)
          : VideoPlayerController.networkUrl(uri);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _controller = controller;
      if (autoPlay) {
        await controller.play();
      }
      setState(() {
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _togglePlayPause() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (mounted) setState(() {});
  }

  Future<void> _shareVideo(VideosVideos video, int index) async {
    final url = video.videoUrl ?? '';
    final title = '$_reciterName — فيديو ${index + 1}';
    await SharePlus.instance.share(
      ShareParams(
        text: '$title — $url — من تطبيق قرآن كريم',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final items = _videos;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: QuranAppBar(
          title: _reciterName,
          showBack: true,
        ),
        body: SafeArea(
          top: false,
          child: items.isEmpty
              ? const EmptyState(
                  title: 'لا توجد فيديوهات لهذا القارئ',
                  icon: Icons.ondemand_video_rounded,
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(MushafSpacing.md),
                      child: Column(
                        children: [
                          BuildVideoItem(
                            controller: _controller,
                            isLoading: _isLoading,
                            errorMessage: _errorMessage,
                            onTap: () => unawaited(_togglePlayPause()),
                            onRetry: () => unawaited(
                              _selectVideo(_activeIndex, autoPlay: true),
                            ),
                            playerBuilder: widget.playerBuilder,
                          ),
                          const SizedBox(height: MushafSpacing.sm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomVideoIconButton(
                                voidCallback: () =>
                                    unawaited(_togglePlayPause()),
                                imageIcon:
                                    (_controller?.value.isPlaying ?? false)
                                        ? Assets.imagesPauseIcon
                                        : Assets.imagesIconPlay,
                              ),
                              CustomVideoIconButton(
                                voidCallback: () => unawaited(
                                  _shareVideo(items[_activeIndex], _activeIndex),
                                ),
                                imageIcon: Assets.imagesShare,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          MushafSpacing.md,
                          0,
                          MushafSpacing.md,
                          MushafSpacing.lg,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: MushafSpacing.sm),
                        itemBuilder: (context, index) {
                          final video = items[index];
                          return VideosDetailsWidget(
                            video: video,
                            title: '$_reciterName — فيديو ${index + 1}',
                            isSelected: index == _activeIndex,
                            isPlaying: index == _activeIndex &&
                                (_controller?.value.isPlaying ?? false),
                            onTap: () => unawaited(
                              _selectVideo(index, autoPlay: true),
                            ),
                            onShare: () =>
                                unawaited(_shareVideo(video, index)),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
