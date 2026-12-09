import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/model/ayat_model.dart';

void main() {
  test('getQuran finishing after close does not throw', () async {
    MainCubit.clearQuranCache();
    final cubit = MainCubit();
    final completer = Completer<AyatModel>();
    final future = cubit.getQuran(fetcher: (_) => completer.future);
    await cubit.close();
    completer.complete(
      AyatModel(
        data: Data(
          surah: [
            Surahs(number: 1, name: 'الفاتحة', ayahs: [
              Ayahs(number: 1, numberInSurah: 1, text: 'بسم الله'),
            ]),
          ],
        ),
      ),
    );
    await expectLater(future, completes);
  });

  test('getQuran failing after close does not throw', () async {
    MainCubit.clearQuranCache();
    final cubit = MainCubit();
    final completer = Completer<AyatModel>();
    final future = cubit.getQuran(fetcher: (_) => completer.future);
    await cubit.close();
    completer.completeError(Exception('network'));
    await expectLater(future, completes);
  });
}
