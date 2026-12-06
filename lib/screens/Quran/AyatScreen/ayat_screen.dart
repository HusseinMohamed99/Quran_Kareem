part of '../../../core/helpers/export_manager/export_manager.dart';

class AyatScreen extends StatefulWidget {
  const AyatScreen({super.key, required this.surahs, required this.number});
  final AyatModel surahs;
  final int number;

  @override
  State<AyatScreen> createState() => _AyatScreenState();
}

class _AyatScreenState extends State<AyatScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MainCubit()..getQuran(),
      child: BlocConsumer<MainCubit, MainState>(
        listener: (context, state) {},
        builder: (context, state) {
          MainCubit mainCubit = MainCubit.get(context);

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
            ),
            child: Container(
              decoration: backgroundImage(),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                extendBody: true,
                appBar: QuranAppBar(
                  title: widget.surahs.data?.surah?[widget.number].name ??
                      'الآيات',
                  showBack: true,
                ),
                body: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SurahNameWidget(
                        surahs: widget.surahs,
                        number: widget.number,
                        mainCubit: mainCubit,
                      ),
                      Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() => _query = value);
                        },
                        style: buildTextStyle(
                          context: context,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: 'ابحث في آيات السورة أو اكتب رقم آية',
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
                      if (state is GetQuranLoading)
                        const AdaptiveIndicator()
                      else
                        Expanded(
                          child: AyatListView(
                            mainCubit: mainCubit,
                            number: widget.number,
                            query: _query,
                          ),
                        ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
