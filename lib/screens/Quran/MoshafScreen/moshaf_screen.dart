part of '../../../core/helpers/export_manager/export_manager.dart';

class MoshafScreen extends StatefulWidget {
  const MoshafScreen({super.key});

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
    return BlocConsumer<MainCubit, MainState>(
      listener: (context, state) {},
      builder: (context, state) {
        final mainCubit = MainCubit.get(context);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
          child: Container(
            decoration: backgroundImage(),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              extendBody: true,
              appBar: const QuranAppBar(
                title: 'المصحف الشريف',
                showBack: true,
              ),
              body: SizedBox(
                width: context.screenWidth,
                height: context.screenHeight,
                child: Column(
                  children: [
                    SizedBox(height: context.screenHeight * .02),
                    const AlBasmalaBannerWidget(),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: mainCubit.setSurahQuery,
                        style: buildTextStyle(
                          context: context,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: 'ابحث باسم السورة أو رقمها',
                          hintStyle: buildTextStyle(
                            context: context,
                            fontSize: 13,
                            color: ColorsManager.kWhiteColor.withValues(alpha: 0.6),
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: ColorsManager.kGoldColor,
                          ),
                          filled: true,
                          fillColor: ColorsManager.kSurfaceColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: ColorsManager.kGoldColor,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: ColorsManager.kGoldColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: ColorsManager.kGoldColor,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    QuranListView(state: state, mainCubit: mainCubit),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
