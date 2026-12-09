part of '../../../../core/helpers/export_manager/export_manager.dart';

class AyatListView extends StatefulWidget {
  const AyatListView({
    super.key,
    required this.mainCubit,
    required this.surahs,
    required this.number,
    this.query = '',
    this.quranTextSize = SettingsStore.defaultQuranTextSize,
    this.initialAyahNumber,
    this.onBeforeAyahPlay,
    this.hideText = false,
  });

  final MainCubit mainCubit;
  final AyatModel surahs;
  final int number;
  final String query;
  final double quranTextSize;
  final int? initialAyahNumber;
  final VoidCallback? onBeforeAyahPlay;
  final bool hideText;

  @override
  State<AyatListView> createState() => _AyatListViewState();
}

class _AyatListViewState extends State<AyatListView> {
  final ScrollController _scrollController = ScrollController();
  bool _didInitialJump = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToInitialAyahIfNeeded(List<Ayahs>? allAyahs, List<int> indices) {
    if (_didInitialJump ||
        widget.initialAyahNumber == null ||
        widget.initialAyahNumber! <= 1 ||
        widget.query.trim().isNotEmpty ||
        allAyahs == null) {
      return;
    }
    _didInitialJump = true;
    final targetPos = indices.indexWhere(
      (idx) => allAyahs[idx].numberInSurah == widget.initialAyahNumber,
    );
    if (targetPos <= 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final estimatedOffset = (targetPos * 170.0).clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      );
      _scrollController.jumpTo(estimatedOffset);
    });
  }

  @override
  Widget build(BuildContext context) {
    final surahList = widget.surahs.data?.surah;
    final allAyahs = (surahList != null &&
            widget.number >= 0 &&
            widget.number < surahList.length)
        ? surahList[widget.number].ayahs
        : null;
    final filteredAyahs = searchAyahs(allAyahs, widget.query);
    // AyahWidget indexes into the FULL ayahs list, so map back to the
    // original indices instead of the filtered positions.
    final indices = filteredAyahs
        .map((ayah) => allAyahs?.indexOf(ayah) ?? -1)
        .where((index) => index >= 0)
        .toList();

    if (widget.query.trim().isNotEmpty && indices.isEmpty) {
      return const EmptyState(
        title: 'لا توجد آية مطابقة لبحثك',
        subtitle: 'جرّب البحث بنص الآية أو برقمها',
      );
    }

    _scrollToInitialAyahIfNeeded(allAyahs, indices);

    // Auto-scroll to the highlighted ayah during continuous recitation.
    final playingAyah = widget.mainCubit.playingAyahNumber;
    if (widget.mainCubit.isContinuousRecitation &&
        playingAyah != null &&
        allAyahs != null) {
      final pos = indices.indexWhere(
        (idx) => allAyahs[idx].numberInSurah == playingAyah,
      );
      if (pos > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_scrollController.hasClients) return;
          final offset = (pos * 170.0).clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          );
          _scrollController.animateTo(
            offset,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        });
      }
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: MushafSpacing.lg),
      itemBuilder: (context, index) {
        return AyahWidget(
          mainCubit: widget.mainCubit,
          surahs: widget.surahs,
          index: indices[index],
          number: widget.number,
          quranTextSize: widget.quranTextSize,
          onBeforePlay: widget.onBeforeAyahPlay,
          hideText: widget.hideText,
        );
      },
      itemCount: indices.length,
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(height: MushafSpacing.sm);
      },
    );
  }
}
