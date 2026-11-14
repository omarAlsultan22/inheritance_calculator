import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/services/inheritance_service.dart';


void main() {
  group('HeirsStats', () {
    test('heirsMap contains 22 heirs', () {
      expect(HeirsStats.heirsMap.length, 22);
    });

    test('heirsMap contains all expected heirs', () {
      expect(HeirsStats.heirsMap.containsKey('الزوج'), true);
      expect(HeirsStats.heirsMap.containsKey('الزوجة'), true);
      expect(HeirsStats.heirsMap.containsKey('الأب'), true);
      expect(HeirsStats.heirsMap.containsKey('الأم'), true);
      expect(HeirsStats.heirsMap.containsKey('الابن'), true);
      expect(HeirsStats.heirsMap.containsKey('البنت'), true);
      expect(HeirsStats.heirsMap.containsKey('الجد'), true);
      expect(HeirsStats.heirsMap.containsKey('الجدة لأب'), true);
      expect(HeirsStats.heirsMap.containsKey('الجدة لأم'), true);
      expect(HeirsStats.heirsMap.containsKey('ابن الابن'), true);
      expect(HeirsStats.heirsMap.containsKey('بنت الابن'), true);
      expect(HeirsStats.heirsMap.containsKey('الأخ الشقيق'), true);
      expect(HeirsStats.heirsMap.containsKey('الأخت الشقيقة'), true);
      expect(HeirsStats.heirsMap.containsKey('الأخ لأب'), true);
      expect(HeirsStats.heirsMap.containsKey('الأخت لأب'), true);
      expect(HeirsStats.heirsMap.containsKey('الأخوة لأم'), true);
      expect(HeirsStats.heirsMap.containsKey('ابن الأخ الشقيق'), true);
      expect(HeirsStats.heirsMap.containsKey('ابن الأخ لأب'), true);
      expect(HeirsStats.heirsMap.containsKey('العم الشقيق'), true);
      expect(HeirsStats.heirsMap.containsKey('العم لأب'), true);
      expect(HeirsStats.heirsMap.containsKey('ابن العم الشقيق'), true);
      expect(HeirsStats.heirsMap.containsKey('ابن العم لأب'), true);
    });

    test('each heir has correct HeirType', () {
      expect(HeirsStats.heirsMap['الزوج']!.heirType, HeirType.husband);
      expect(HeirsStats.heirsMap['الزوجة']!.heirType, HeirType.wife);
      expect(HeirsStats.heirsMap['الأب']!.heirType, HeirType.father);
      expect(HeirsStats.heirsMap['الأم']!.heirType, HeirType.mother);
      expect(HeirsStats.heirsMap['الابن']!.heirType, HeirType.son);
      expect(HeirsStats.heirsMap['البنت']!.heirType, HeirType.daughter);
    });

    test('inheritanceState is shared across all heirs', () {
      final state = HeirsStats.inheritanceState;

      for (final heir in HeirsStats.heirsMap.values) {
        expect(heir.state, same(state));
      }
    });

    test('some heirs have count 1', () {
      expect(HeirsStats.heirsMap['الزوجة']!.count, 1);
      expect(HeirsStats.heirsMap['الابن']!.count, 1);
      expect(HeirsStats.heirsMap['البنت']!.count, 1);
    });

    test('husband has count 0 (default)', () {
      expect(HeirsStats.heirsMap['الزوج']!.count, 0);
    });

    test('father has count 0 (default)', () {
      expect(HeirsStats.heirsMap['الأب']!.count, 0);
    });
  });
}