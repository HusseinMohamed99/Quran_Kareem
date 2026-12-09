part of './../../core/helpers/export_manager/export_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.initialLastRead});

  /// Optional override for widget tests; when null, loads from [ReadingStore].
  final ReadingPosition? initialLastRead;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ReadingPosition? _lastRead;

  @override
  void initState() {
    super.initState();
    if (widget.initialLastRead != null) {
      _lastRead = widget.initialLastRead;
    } else {
      unawaited(_loadLastRead());
    }
  }

  Future<void> _loadLastRead() async {
    final pos = await ReadingStore.loadLastRead();
    if (!mounted) return;
    setState(() => _lastRead = pos);
  }

  Future<void> _openLastRead(ReadingPosition pos) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => AyatScreen(
          surahs: AyatModel(),
          number: pos.surah - 1,
          initialAyahNumber: pos.ayah,
        ),
      ),
    );
    await _loadLastRead();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: QuranAppBar(
          title: 'القرآن الكريم',
          showBack: false,
          actions: [
            IconButton(
              icon: Icon(Icons.search_rounded, color: colors.gold),
              tooltip: 'البحث في القرآن',
              onPressed: () {
                navigateTo(
                  context,
                  QuranSearchView(
                    onOpenAyah: (surahIndex, ayahNumber) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => AyatScreen(
                            surahs: AyatModel(),
                            number: surahIndex,
                            initialAyahNumber: ayahNumber,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            IconButton(
              icon: Icon(Icons.settings_outlined, color: colors.gold),
              tooltip: 'الإعدادات',
              onPressed: () {
                navigateTo(context, const SettingsScreen());
              },
            ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(MushafSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_lastRead != null) ...[
                  _ContinueReadingCard(
                    position: _lastRead!,
                    onTap: () => unawaited(_openLastRead(_lastRead!)),
                  ),
                  const SizedBox(height: MushafSpacing.md),
                ],
                _HomeBannerCard(),
                const SizedBox(height: MushafSpacing.md),
                AyahOfTheDayCard(
                  onOpenAyah: (surahIndex, ayahNumber) {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => AyatScreen(
                          surahs: AyatModel(),
                          number: surahIndex,
                          initialAyahNumber: ayahNumber,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: MushafSpacing.md),
                GoldButton(
                  label: 'ختمة القرآن وتتبع التقدم',
                  icon: Icons.track_changes_rounded,
                  expanded: true,
                  onPressed: () {
                    navigateTo(context, const KhatmaView());
                  },
                ),
                const SizedBox(height: MushafSpacing.md),
                GoldButton(
                  label: 'إحصائياتي',
                  icon: Icons.bar_chart_rounded,
                  expanded: true,
                  onPressed: () {
                    navigateTo(context, const StatsView());
                  },
                ),
                const SizedBox(height: MushafSpacing.md),
                GoldButton(
                  label: 'التنقل السريع: جزء أو سورة وآية',
                  icon: Icons.explore_rounded,
                  expanded: true,
                  onPressed: () {
                    navigateTo(context, const QuickNavigationView());
                  },
                ),
                const SizedBox(height: MushafSpacing.md),
                GoldButton(
                  label: 'وضع المصحف بالصفحات',
                  icon: Icons.auto_stories_rounded,
                  expanded: true,
                  onPressed: () {
                    navigateTo(context, const MushafPagesView());
                  },
                ),
                const SizedBox(height: MushafSpacing.md),
                GridItemList(onReturnFromNavigation: _loadLastRead),
                const SizedBox(height: MushafSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueReadingCard extends StatelessWidget {
  const _ContinueReadingCard({
    required this.position,
    required this.onTap,
  });

  final ReadingPosition position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: MushafRadius.borderLg,
        side: BorderSide(color: colors.gold),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: MushafRadius.borderLg,
        child: Padding(
          padding: const EdgeInsets.all(MushafSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.gold.withValues(alpha: 0.16),
                  borderRadius: MushafRadius.borderSm,
                ),
                child: Icon(
                  Icons.bookmark_added_rounded,
                  color: colors.gold,
                ),
              ),
              const SizedBox(width: MushafSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'متابعة القراءة',
                      style: MushafTypography.caption(color: colors.gold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      position.surahName,
                      textDirection: TextDirection.rtl,
                      style: MushafTypography.quran(
                        color: colors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    Text(
                      'Continue from Ayah ${position.ayah}',
                      style: MushafTypography.body(
                        color: colors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colors.gold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeBannerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MushafSpacing.lg,
        vertical: MushafSpacing.lg,
      ),
      decoration: BoxDecoration(
        borderRadius: MushafRadius.borderXl,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.emerald,
            colors.surface,
          ],
        ),
        border: Border.all(color: colors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            Assets.imagesAlBasmala,
            height: 42,
            colorFilter: const ColorFilter.mode(
              Colors.white,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: MushafSpacing.sm),
          Text(
            'مصحف نور • تلاوة وتدبّر واستماع',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: MushafTypography.body(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
