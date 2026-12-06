part of './../../core/helpers/export_manager/export_manager.dart';

class LayoutPage extends StatefulWidget {
  const LayoutPage({super.key, this.initialOnboardingSeen});

  /// Optional override for widget tests; when null, loads from [OnboardingStore].
  final bool? initialOnboardingSeen;

  @override
  State<LayoutPage> createState() => _LayoutPageState();
}

class _LayoutPageState extends State<LayoutPage> {
  bool? _onboardingSeen;
  bool _updateCheckTriggered = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialOnboardingSeen != null) {
      _onboardingSeen = widget.initialOnboardingSeen;
    } else {
      unawaited(_loadOnboardingSeen());
    }
  }

  Future<void> _loadOnboardingSeen() async {
    final seen = await OnboardingStore.isSeen();
    if (!mounted) return;
    setState(() => _onboardingSeen = seen);
  }

  void _triggerUpdateCheckOnce() {
    if (_updateCheckTriggered) return;
    _updateCheckTriggered = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(checkForUpdate(context));
      }
    });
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
        body: BlocConsumer<InternetCubit, InternetState>(
          listener: (context, state) {
            if (state == InternetState.gained) {
              _triggerUpdateCheckOnce();
            }
          },
          builder: (context, state) {
            if (state == InternetState.gained) {
              _triggerUpdateCheckOnce();
              if (_onboardingSeen == null) {
                return const LoadingIndicator();
              }
              if (_onboardingSeen == false) {
                return OnBoardingScreen(
                  onCompleted: () {
                    if (mounted) {
                      setState(() => _onboardingSeen = true);
                    }
                  },
                );
              }
              return const HomeScreen();
            } else if (state == InternetState.lost) {
              return SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(MushafSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          Assets.imagesErrorOptimized,
                          height: 180,
                        ),
                        const SizedBox(height: MushafSpacing.md),
                        ErrorState(
                          title: 'لا يوجد اتصال بالإنترنت',
                          message:
                              'يرجى التحقق من اتصالك بالإنترنت ثم إعادة المحاولة.',
                          onRetry: () {
                            unawaited(
                              context.read<InternetCubit>().checkConnection(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            } else {
              return const LoadingIndicator();
            }
          },
        ),
      ),
    );
  }
}
