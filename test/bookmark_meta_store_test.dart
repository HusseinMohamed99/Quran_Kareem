import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/features/bookmarks/data/bookmark_meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('bookmark meta round trip', () async {
    SharedPreferences.setMockInitialValues({});
    await BookmarkMetaStore.save({
      '2:255': const BookmarkMeta(colorIndex: 2, note: 'آية الكرسي'),
    });
    final loaded = await BookmarkMetaStore.load();
    expect(loaded['2:255']?.colorIndex, 2);
    expect(loaded['2:255']?.note, 'آية الكرسي');
  });
}
