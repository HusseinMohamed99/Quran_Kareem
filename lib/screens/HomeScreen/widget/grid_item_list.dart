part of './../../../core/helpers/export_manager/export_manager.dart';

class GridItemList extends StatelessWidget {
  const GridItemList({super.key, this.onReturnFromNavigation});

  final Future<void> Function()? onReturnFromNavigation;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildGridRow(
          context,
          items: [
            _GridItemData(
              titleAR: 'القرآن',
              titleEN: 'Quran',
              icon: Icons.menu_book_rounded,
              onTap: () {
                _navigateWithCubit(
                  context,
                  MainCubit()
                    ..getQuran()
                    ..getSurahEN(),
                  const MoshafScreen(),
                );
              },
            ),
            _GridItemData(
              titleAR: 'راديو',
              titleEN: 'Radio',
              icon: Icons.radio_rounded,
              onTap: () {
                _navigateWithCubit(
                  context,
                  MainCubit()..getRadio(),
                  const RadioScreen(),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: MushafSpacing.md),
        _buildGridRow(
          context,
          items: [
            _GridItemData(
              titleAR: 'روايات',
              titleEN: 'Rewayat',
              icon: Icons.auto_stories_rounded,
              onTap: () {
                _navigateWithCubit(
                  context,
                  MainCubit()..getRiwayat(),
                  const RiwayatScreen(),
                );
              },
            ),
            _GridItemData(
              titleAR: 'تفسير',
              titleEN: 'Tafasir',
              icon: Icons.headphones_rounded,
              onTap: () {
                _navigateWithCubit(
                  context,
                  MainCubit()..getTafasir(),
                  const TafasirScreen(),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: MushafSpacing.md),
        _buildGridRow(
          context,
          items: [
            _GridItemData(
              titleAR: 'القراء',
              titleEN: 'Reciters',
              icon: Icons.record_voice_over_rounded,
              onTap: () {
                _navigateWithCubit(
                  context,
                  MainCubit()..getReciters(),
                  const RecitersScreen(),
                );
              },
            ),
            _GridItemData(
              titleAR: 'فيديوهات',
              titleEN: 'Videos',
              icon: Icons.play_circle_outline_rounded,
              onTap: () {
                _navigateWithCubit(
                  context,
                  MainCubit()..getVideo(),
                  const VideoScreen(),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGridRow(
    BuildContext context, {
    required List<_GridItemData> items,
  }) {
    return Row(
      children: [
        Expanded(
          child: BuildGridItem(
            titleAR: items[0].titleAR,
            titleEN: items[0].titleEN,
            icon: items[0].icon,
            function: items[0].onTap,
          ),
        ),
        const SizedBox(width: MushafSpacing.md),
        Expanded(
          child: BuildGridItem(
            titleAR: items[1].titleAR,
            titleEN: items[1].titleEN,
            icon: items[1].icon,
            function: items[1].onTap,
          ),
        ),
      ],
    );
  }

  void _navigateWithCubit(
    BuildContext context,
    MainCubit cubit,
    Widget screen,
  ) {
    unawaited(
      Navigator.of(context)
          .push(
            MaterialPageRoute<void>(
              builder: (context) => BlocProvider(
                create: (context) => cubit,
                child: screen,
              ),
            ),
          )
          .then((_) => onReturnFromNavigation?.call()),
    );
  }
}

class _GridItemData {
  const _GridItemData({
    required this.titleAR,
    required this.titleEN,
    required this.icon,
    required this.onTap,
  });

  final String titleAR;
  final String titleEN;
  final IconData icon;
  final VoidCallback onTap;
}
