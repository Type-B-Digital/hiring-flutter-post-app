import 'package:flutter_test/flutter_test.dart';
import 'package:news_bay/library.dart';

void main() {
  group('setIndex', () {
    test('setIndex_withDifferentIndex_updatesSelectedIndexAndNotifies', () {
      final provider = NavigationProvider();
      var notifyCount = 0;
      provider.addListener(() => notifyCount++);

      provider.setIndex(3);

      expect(provider.selectedIndex, 3);
      expect(notifyCount, 1);
    });

    test('setIndex_withSameIndex_doesNotNotify', () {
      final provider = NavigationProvider();
      var notifyCount = 0;
      provider.addListener(() => notifyCount++);

      provider.setIndex(0); // already the default selected index

      expect(provider.selectedIndex, 0);
      expect(notifyCount, 0);
    });

    test('setIndex_calledMultipleTimesWithDifferentValues_notifiesEachTime', () {
      final provider = NavigationProvider();
      var notifyCount = 0;
      provider.addListener(() => notifyCount++);

      provider.setIndex(1);
      provider.setIndex(4);
      provider.setIndex(4); // no-op, same as current

      expect(provider.selectedIndex, 4);
      expect(notifyCount, 2);
    });
  });
}
