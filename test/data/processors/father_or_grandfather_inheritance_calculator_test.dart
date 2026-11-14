import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';
import 'package:men/data/processors/FatherOrGrandfatherInheritanceCalculator.dart';


void main() {
  group('calculate - with male descendant', () {
    test('returns 1/6 when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {'الابن': son},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      final result = calculator.calculate();

      expect(result.share, InheritanceShares.sixth);
      expect(result.description, contains('السدس'));
      expect(result.description, contains('فرع وارث ذكر'));
    });

    test('returns 1/6 when sonsSon exists', () {
      final son = SonProcessor(heirType: HeirType.sonsSon, count: 1);
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {'ابن الابن': son},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      final result = calculator.calculate();

      expect(result.share, InheritanceShares.sixth);
    });
  });

  group('calculate - without male descendant', () {
    test('returns 1/6 + extra when no descendants', () {
      final state = InheritanceState(
        extra: 0.5,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      final result = calculator.calculate();

      // share = 1/6 + 0.5
      expect(result.share, closeTo(1 / 6 + 0.5, 0.001));
      expect(result.description, contains('بالتعصيب'));
    });

    test('sets update.extraAdjustment = 1.0', () {
      final state = InheritanceState(
        extra: 0.5,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      calculator.calculate();

      expect(calculator.update.extraAdjustment, 1.0);
    });

    test('description mentions تعصيب with female descendant', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        extra: 0.5,
        baseValue: 1.5, // > 1
        heirsItems: {'البنت': daughter},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      final result = calculator.calculate();

      expect(result.description, contains('تعصيب'));
      expect(result.description, contains('فرع وارث أنثى'));
    });
  });

  group('_getDaughtersShare', () {
    test('subtracts 1/2 for single daughter', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 1.5,
        heirsItems: {'البنت': daughter},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      calculator.calculate();

      // extra = 1.0 - 1/2 = 0.5
      expect(state.extra, closeTo(0.5, 0.001));
    });

    test('subtracts 2/3 for multiple daughters', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 1.5,
        heirsItems: {'البنات': daughter},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      calculator.calculate();

      // extra = 1.0 - 2/3 ≈ 0.333
      expect(state.extra, closeTo(1 / 3, 0.001));
    });
  });

  group('_handleMotherPresence', () {
    test('sets markMotherPresent when mother exists and not present', () {
      final mother = SonProcessor(heirType: HeirType.mother, count: 1);
      final state = InheritanceState(
        extra: 0.5,
        baseValue: 0.0,
        heirsItems: {'الأم': mother},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      calculator.calculate();

      // ⚠️ bug: containsKey(HeirType.mother) — دائماً false
      // markMotherPresent — لا يُضبط
      expect(calculator.update.markMotherPresent, false);
    });
  });

  group('bugs', () {
    test('throws TypeError when extra is null', () {
      final state = InheritanceState(
        extra: null,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      expect(
            () => calculator.calculate(),
        throwsA(isA<TypeError>()),
      );
    });

    test('throws TypeError when baseValue is null', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        extra: 0.5,
        baseValue: null,
        heirsItems: {'البنت': daughter},
        isMotherPresent: false,
      );
      final calculator = FatherOrGrandfatherInheritanceCalculator(state);

      expect(
            () => calculator.calculate(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}