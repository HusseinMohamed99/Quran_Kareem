import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/features/backup/data/backup_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('backup export/import round trip', () async {
    SharedPreferences.setMockInitialValues({
      'bookmarked_ayahs': ['2:255'],
      'ayah_reciter_edition': 'ar.husary',
    });
    final backup = await BackupService.exportBackup();
    SharedPreferences.setMockInitialValues({});
    expect(await BackupService.importBackup(backup), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('bookmarked_ayahs'), ['2:255']);
    expect(prefs.getString('ayah_reciter_edition'), 'ar.husary');
    expect(await BackupService.importBackup('not json'), isFalse);
  });
}
