part of './../../core/helpers/export_manager/export_manager.dart';

class RecitersScreen extends StatefulWidget {
  const RecitersScreen({super.key});

  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  bool _favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MainCubit()..getReciters()..loadFavoriteReciters(),
      child: BlocConsumer<MainCubit, MainState>(
        listener: (context, state) {},
        builder: (context, state) {
          MainCubit mainCubit = MainCubit.get(context);
          final displayedModel = _favoritesOnly
              ? RecitersModel(reciters: mainCubit.favoriteReciters)
              : mainCubit.recitersModel ?? RecitersModel();
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
            ),
            child: Container(
              decoration: backgroundImage(),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                extendBody: true,
                appBar: const QuranAppBar(
                  title: 'القراء',
                  showBack: true,
                ),
                body: Column(
                  children: [
                    Expanded(
                      flex: 1,
                      child: SvgPicture.asset(
                        Assets.imagesHelal,
                        width: context.screenWidth * .2,
                        height: context.screenHeight * .2,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        children: [
                          Text(
                            'المفضلة فقط',
                            style: buildTextStyle(
                              context: context,
                              fontSize: 14,
                              color: ColorsManager.kGoldColor,
                            ),
                          ),
                          const Spacer(),
                          Switch(
                            value: _favoritesOnly,
                            activeThumbColor: ColorsManager.kGoldColor,
                            onChanged: (value) {
                              setState(() => _favoritesOnly = value);
                            },
                          ),
                        ],
                      ),
                    ),
                    if (state is GetRecitersLoading)
                      const AdaptiveIndicator()
                    else if (_favoritesOnly &&
                        displayedModel.reciters!.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text(
                            'لا توجد مقرئين في المفضلة بعد',
                            style: TextStyle(
                              color: ColorsManager.kWhiteColor,
                            ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        flex: 3,
                        child: ListView.separated(
                          scrollDirection: Axis.vertical,
                          itemBuilder: (context, index) {
                            return RecitersWidget(
                              recitersModel: displayedModel,
                              index: index,
                              mainCubit: mainCubit,
                            );
                          },
                          itemCount: displayedModel.reciters?.length ?? 0,
                          separatorBuilder: (BuildContext context, int index) {
                            return SizedBox(
                              height: 20.h,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
