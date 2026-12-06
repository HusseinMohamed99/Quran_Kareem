part of './../../core/helpers/export_manager/export_manager.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key, this.onCompleted});

  /// Optional callback invoked after persisting `onboarding_seen = true`.
  /// When null, navigates to [HomeScreen] via [Navigator.pushReplacement].
  final VoidCallback? onCompleted;

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      title: 'القرآن الكريم • Quran Kareem',
      arabicAccent: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
      description:
          'رفيقك اليومي لتلاوة القرآن الكريم وتدبّر آياته بتصميم هادئ ومريح للعين ليلاً ونهاراً.',
      assetPath: Assets.imagesOnBoardingLogo,
      icon: Icons.auto_awesome_rounded,
    ),
    _OnboardingPageData(
      title: 'اقرأ وابحث بسهولة',
      arabicAccent: 'قائمة السور • البحث • العلامات',
      description:
          'تصفّح السور كاملة، وابحث باسم السورة أو رقمها أو بنص الآية مع إمكانية حفظ علامات القراءة.',
      assetPath: Assets.imagesAlQuran,
      icon: Icons.menu_book_rounded,
    ),
    _OnboardingPageData(
      title: 'استمع بخشوع',
      arabicAccent: 'القراء • الإذاعة • التفسير',
      description:
          'استمع لتلاوات كبار القراء، وتابع الإذاعة القرآنية المباشرة والتفسير الصوتي في أي وقت.',
      assetPath: Assets.imagesHelal,
      icon: Icons.headphones_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await OnboardingStore.markSeen();
    if (!mounted) return;
    if (widget.onCompleted != null) {
      widget.onCompleted!();
    } else {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => const HomeScreen(),
        ),
      );
    }
  }

  void _goToNextPage() {
    if (_currentPage < _pages.length - 1) {
      unawaited(
        _pageController.nextPage(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        ),
      );
    } else {
      unawaited(_completeOnboarding());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final isLastPage = _currentPage == _pages.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(MushafSpacing.lg),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!isLastPage)
                      TextButton(
                        onPressed: _completeOnboarding,
                        child: Text(
                          'Skip',
                          style: MushafTypography.body(
                            color: colors.gold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 48),
                  ],
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return _OnboardingPageView(
                        page: page,
                        isWelcome: index == 0,
                      );
                    },
                  ),
                ),
                const SizedBox(height: MushafSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_pages.length, (index) {
                    final active = index == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active ? colors.gold : colors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: MushafSpacing.lg),
                GoldButton(
                  label: isLastPage ? 'Get Started' : 'Next',
                  expanded: true,
                  onPressed: _goToNextPage,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.title,
    required this.arabicAccent,
    required this.description,
    required this.assetPath,
    required this.icon,
  });

  final String title;
  final String arabicAccent;
  final String description;
  final String assetPath;
  final IconData icon;
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({
    required this.page,
    required this.isWelcome,
  });

  final _OnboardingPageData page;
  final bool isWelcome;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 170,
              height: 170,
              padding: const EdgeInsets.all(MushafSpacing.lg),
              decoration: BoxDecoration(
                color: colors.card,
                shape: BoxShape.circle,
                border: Border.all(color: colors.gold.withValues(alpha: 0.4)),
              ),
              child: isWelcome
                  ? const OnBoardingImage()
                  : SvgPicture.asset(
                      page.assetPath,
                      fit: BoxFit.contain,
                      colorFilter: ColorFilter.mode(
                        colors.gold,
                        BlendMode.srcIn,
                      ),
                    ),
            ),
            const SizedBox(height: MushafSpacing.lg),
            Text(
              page.arabicAccent,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: isWelcome
                  ? MushafTypography.quran(
                      color: colors.gold,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    )
                  : MushafTypography.caption(color: colors.gold),
            ),
            const SizedBox(height: MushafSpacing.sm),
            Text(
              page.title,
              textAlign: TextAlign.center,
              style: MushafTypography.headline(color: colors.textPrimary),
            ),
            const SizedBox(height: MushafSpacing.md),
            Text(
              page.description,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: MushafTypography.body(
                color: colors.textMuted,
                fontSize: 15,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Returns `true` if [currentVersion] is strictly older than [targetVersion].
///
/// Compares numeric dot-separated segments (stripping any `+build` suffix),
/// treating missing trailing segments as `0`.
bool isVersionOlder(String currentVersion, String targetVersion) {
  final currentParts = _parseVersionParts(currentVersion);
  final targetParts = _parseVersionParts(targetVersion);
  final maxLen = currentParts.length > targetParts.length
      ? currentParts.length
      : targetParts.length;

  for (var i = 0; i < maxLen; i++) {
    final current = i < currentParts.length ? currentParts[i] : 0;
    final target = i < targetParts.length ? targetParts[i] : 0;
    if (current < target) return true;
    if (current > target) return false;
  }
  return false;
}

List<int> _parseVersionParts(String version) {
  final clean = version.split('+').first.split('-').first.trim();
  if (clean.isEmpty) return const <int>[0];
  return clean.split('.').map((part) => int.tryParse(part.trim()) ?? 0).toList();
}

Future<void> checkForUpdate(
  BuildContext context, {
  FirebaseRemoteConfig? remoteConfig,
  PackageInfo? packageInfo,
}) async {
  try {
    final config = remoteConfig ?? FirebaseRemoteConfig.instance;
    final info = packageInfo ?? await PackageInfo.fromPlatform();
    final currentVersion = info.version;

    await config.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(hours: 1),
      ),
    );

    await config.setDefaults(<String, dynamic>{
      'latest_version': currentVersion,
      'min_supported_version': currentVersion,
    });

    await config.fetchAndActivate();

    final latestVersion = config.getString('latest_version');
    final minSupportedVersion = config.getString('min_supported_version');

    if (isVersionOlder(currentVersion, minSupportedVersion)) {
      if (context.mounted) {
        await showUpdateDialog(
          context,
          forceUpdate: true,
          packageName: info.packageName,
        );
      }
    } else if (isVersionOlder(currentVersion, latestVersion)) {
      if (context.mounted) {
        await showUpdateDialog(
          context,
          forceUpdate: false,
          packageName: info.packageName,
        );
      }
    }
  } catch (e) {
    debugPrint('Error fetching remote config: $e');
  }
}

Future<void> showUpdateDialog(
  BuildContext context, {
  bool forceUpdate = false,
  String? packageName,
}) async {
  final resolvedPackageName =
      packageName ?? (await PackageInfo.fromPlatform()).packageName;
  if (!context.mounted) return;

  final storeUrl =
      'https://play.google.com/store/apps/details?id=$resolvedPackageName';

  await showDialog<void>(
    context: context,
    barrierDismissible: !forceUpdate,
    builder: (BuildContext dialogContext) {
      final colors = dialogContext.mushafColors;
      return PopScope(
        canPop: !forceUpdate,
        child: AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: MushafRadius.borderLg,
            side: BorderSide(color: colors.border),
          ),
          title: Text(
            forceUpdate ? 'تحديث إلزامي مطلوب' : 'تحديث جديد متاح',
            textDirection: TextDirection.rtl,
            style: MushafTypography.title(color: colors.textPrimary),
          ),
          content: Text(
            forceUpdate
                ? 'هذا الإصدار لم يعد مدعومًا. يرجى تحديث التطبيق الآن للاستمرار.'
                : 'يوجد إصدار جديد من التطبيق. يُفضل تحديث التطبيق للحصول على أحدث الميزات.',
            textDirection: TextDirection.rtl,
            style: MushafTypography.body(color: colors.textMuted, fontSize: 14),
          ),
          actions: <Widget>[
            if (!forceUpdate)
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  'لاحقًا',
                  style: MushafTypography.body(
                    color: colors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            TextButton(
              onPressed: () async {
                try {
                  await launchUpdateUrl(storeUrl);
                } catch (e) {
                  debugPrint('$e');
                }
              },
              child: Text(
                'Update now',
                style: MushafTypography.body(
                  color: colors.gold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> launchUpdateUrl(
  String url, {
  Future<bool> Function(Uri uri, {LaunchMode mode})? launcher,
}) async {
  final invokeLaunch = launcher ?? launchUrl;
  final ok = await invokeLaunch(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!ok) {
    throw Exception('لا يمكن فتح الرابط $url');
  }
}
