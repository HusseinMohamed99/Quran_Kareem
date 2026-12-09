import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';

void main() {
  test('ayah repeat count is clamped and stored', () async {
    final cubit = MainCubit();
    expect(cubit.ayahRepeatCount, 1);
    cubit.setAyahRepeatCount(5);
    expect(cubit.ayahRepeatCount, 5);
    cubit.setAyahRepeatCount(99);
    expect(cubit.ayahRepeatCount, 20);
    cubit.setAyahRepeatCount(0);
    expect(cubit.ayahRepeatCount, 1);
    await cubit.close();
  });
}
