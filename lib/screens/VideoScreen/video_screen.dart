part of './../../core/helpers/export_manager/export_manager.dart';

class VideoScreen extends StatelessWidget {
  const VideoScreen({super.key, this.cubit});

  /// Optional cubit override for widget tests.
  final MainCubit? cubit;

  Widget _buildBody(BuildContext context, MainState state) {
    final mainCubit = MainCubit.get(context);
    final colors = context.mushafColors;
    final list = mainCubit.videosModel?.videos ?? const <Videos>[];
    final isLoading = state is GetVideosLoading && list.isEmpty;
    final isError = state is GetVideosError && list.isEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: const QuranAppBar(
          title: 'فيديوهات قرآنية',
          showBack: true,
        ),
        body: SafeArea(
          top: false,
          child: isLoading
              ? const LoadingIndicator()
              : isError
                  ? ErrorState(
                      title: 'تعذّر تحميل الفيديوهات',
                      message: state.error,
                      onRetry: () => unawaited(mainCubit.getVideo()),
                    )
                  : list.isEmpty
                      ? const EmptyState(
                          title: 'لا توجد فيديوهات متاحة حالياً',
                          icon: Icons.play_circle_outline_rounded,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(MushafSpacing.md),
                          itemBuilder: (context, index) {
                            return VideoListItem(
                              mainCubit: mainCubit,
                              index: index,
                            );
                          },
                          itemCount: list.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: MushafSpacing.sm),
                        ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final builder = BlocBuilder<MainCubit, MainState>(builder: _buildBody);

    if (cubit != null) {
      return BlocProvider<MainCubit>.value(
        value: cubit!,
        child: builder,
      );
    }
    return builder;
  }
}
