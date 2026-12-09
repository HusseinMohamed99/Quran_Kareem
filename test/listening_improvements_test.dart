import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';

void main() {
  test('playback speed and sleep timer state', () async {
    final cubit = MainCubit();
    expect(cubit.playbackSpeed, 1);
    await cubit.setPlaybackSpeed(1.5);
    expect(cubit.playbackSpeed, 1.5);
    await cubit.setPlaybackSpeed(9);
    expect(cubit.playbackSpeed, 2);
    cubit.setSleepTimer(30);
    expect(cubit.sleepTimerMinutes, 30);
    cubit.setSleepTimer(0);
    expect(cubit.sleepTimerMinutes, 0);
    await cubit.close();
  });
}
