import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/shared/favorites/favorites_store.dart';

void main() {
  group('FavoritesStore.encodeIds', () {
    test('sorts ids and converts them to strings', () {
      expect(FavoritesStore.encodeIds({3, 1, 2}), ['1', '2', '3']);
    });

    test('empty set encodes to an empty list', () {
      expect(FavoritesStore.encodeIds({}), isEmpty);
    });
  });

  group('FavoritesStore.decodeIds', () {
    test('decodes string ids back to a set of ints', () {
      expect(FavoritesStore.decodeIds(['1', '2', '3']), {1, 2, 3});
    });

    test('ignores values that are not numbers', () {
      expect(FavoritesStore.decodeIds(['1', 'abc', '', '2']), {1, 2});
    });

    test('null decodes to an empty set', () {
      expect(FavoritesStore.decodeIds(null), isEmpty);
    });
  });
}
