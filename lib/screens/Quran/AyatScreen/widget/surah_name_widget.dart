part of '../../../../core/helpers/export_manager/export_manager.dart';

class SurahNameWidget extends StatefulWidget {
  const SurahNameWidget({
    super.key,
    required this.surahs,
    required this.number,
    required this.mainCubit,
  });

  final AyatModel surahs;
  final int number;
  final MainCubit mainCubit;

  @override
  State<SurahNameWidget> createState() => _SurahNameWidgetState();
}

class _SurahNameWidgetState extends State<SurahNameWidget> {
  AudioPlayer? _audioPlayer;
  StreamSubscription<PlayerState>? _stateSub;
  bool isPlaying = false;
  bool _downloaded = false;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    unawaited(_checkDownloaded());
  }

  Future<void> _checkDownloaded() async {
    final downloaded =
        await OfflineAudioService.isDownloaded(widget.number + 1);
    if (!mounted) return;
    setState(() => _downloaded = downloaded);
  }

  Future<void> _toggleDownload() async {
    if (_downloading) return;
    if (_downloaded) {
      await OfflineAudioService.deleteSurah(widget.number + 1);
      if (!mounted) return;
      setState(() => _downloaded = false);
      return;
    }
    setState(() => _downloading = true);
    final ok = await OfflineAudioService.downloadSurah(widget.number + 1);
    if (!mounted) return;
    setState(() {
      _downloading = false;
      _downloaded = ok;
    });
  }

  AudioPlayer _ensurePlayer() {
    if (_audioPlayer != null) return _audioPlayer!;
    final player = AudioPlayer();
    _audioPlayer = player;
    _stateSub = player.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      if (state == PlayerState.completed) {
        setState(() => isPlaying = false);
      }
    });
    return player;
  }

  Future<void> stopPlayback() async {
    if (!isPlaying && _audioPlayer == null) return;
    await _audioPlayer?.stop();
    if (mounted) {
      setState(() => isPlaying = false);
    }
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _playPauseAudio() async {
    final player = _ensurePlayer();
    if (isPlaying) {
      await player.pause();
    } else {
      await widget.mainCubit.stopAyahAudio();
      if (_downloaded) {
        final file =
            await OfflineAudioService.fileFor(widget.number + 1);
        await player.play(DeviceFileSource(file.path));
      } else {
        await player.play(
          UrlSource(OfflineAudioService.surahAudioUrl(widget.number + 1)),
        );
      }
    }
    if (mounted) {
      setState(() => isPlaying = !isPlaying);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final surahList = widget.surahs.data?.surah;
    final surah = (surahList != null &&
            widget.number >= 0 &&
            widget.number < surahList.length)
        ? surahList[widget.number]
        : null;
    final ayahCount = surah?.ayahs?.length;
    final revelation = switch (surah?.revelationType) {
      'Meccan' => 'مكية',
      'Medinan' => 'مدنية',
      _ => '',
    };

    return Container(
      padding: const EdgeInsets.all(MushafSpacing.md),
      decoration: BoxDecoration(
        borderRadius: MushafRadius.borderLg,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.emerald,
            colors.card,
          ],
        ),
        border: Border.all(color: colors.gold.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(MushafSpacing.sm),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: MushafRadius.borderMd,
            ),
            child: SvgPicture.asset(
              Assets.imagesQuran,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: MushafSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  surah?.name ?? ReadingStore.surahName(widget.number + 1),
                  textDirection: TextDirection.rtl,
                  style: MushafTypography.quran(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (revelation.isNotEmpty) revelation,
                    if (ayahCount != null) '$ayahCount آية',
                  ].join(' • '),
                  style: MushafTypography.caption(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: MushafSpacing.sm),
                InkWell(
                  onTap: _playPauseAudio,
                  borderRadius: MushafRadius.borderSm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: MushafSpacing.md,
                      vertical: MushafSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: colors.gold,
                      borderRadius: MushafRadius.borderSm,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: colors.onGold,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            isPlaying ? 'إيقاف السورة' : 'تشغيل السورة كاملة',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: MushafTypography.body(
                              color: colors.onGold,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: MushafSpacing.sm),
                TextButton.icon(
                  onPressed: _downloading ? null : _toggleDownload,
                  icon: Icon(
                    _downloaded
                        ? Icons.download_done_rounded
                        : Icons.download_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: Text(
                    _downloading
                        ? 'جاري التحميل...'
                        : _downloaded
                            ? 'محملة للاستماع دون إنترنت • حذف'
                            : 'تحميل للاستماع دون إنترنت',
                    style: MushafTypography.caption(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
