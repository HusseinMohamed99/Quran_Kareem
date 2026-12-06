part of '../../../core/helpers/export_manager/export_manager.dart';

class MoshafScreen extends StatefulWidget {
  const MoshafScreen({super.key, this.cubit});

  /// Optional cubit override for widget tests.
  final MainCubit? cubit;

  @override
  State<MoshafScreen> createState() => _MoshafScreenState();
}

class _MoshafScreenState extends State<MoshafScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = BlocBuilder<MainCubit, MainState>(
      builder: (context, state) {
        final mainCubit = MainCubit.get(context);
        final colors = context.mushafColors;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: colors.background,
            appBar: const QuranAppBar(
              title: 'المصحف الشريف',
              showBack: true,
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    MushafSpacing.md,
                    MushafSpacing.md,
                    MushafSpacing.md,
                    MushafSpacing.sm,
                  ),
                  child: SearchField(
                    controller: _searchController,
                    hintText: 'ابحث باسم السورة أو رقمها',
                    onChanged: mainCubit.setSurahQuery,
                    onClear: mainCubit.clearSurahQuery,
                  ),
                ),
                QuranListView(state: state, mainCubit: mainCubit),
              ],
            ),
          ),
        );
      },
    );

    if (widget.cubit != null) {
      return BlocProvider<MainCubit>.value(
        value: widget.cubit!,
        child: child,
      );
    }
    return child;
  }
}
