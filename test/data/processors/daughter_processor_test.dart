import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';


void main() {
  group('DaughterProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
      );

      expect(processor.heirName, 'البنت');
    });

    test('returns plural name when count >= 2', () {
      final processor = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 2,
      );

      expect(processor.heirName, 'البنات');
    });

    test('returns plural name when count is 3', () {
      final processor = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 3,
      );

      expect(processor.heirName, 'البنات');
    });
  });

  group('DaughterProcessor.getResult', () {
    test('returns InheritingApplication with correct heirName', () {
      final processor = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}, extra: 1.0, baseValue: 0.0),
      );

      final result = processor.getResult();

      expect(result, isA<InheritingApplication>());
      expect(result.heirName, 'البنت');
    });

    test('uses count from processor', () {
      final processor = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}, extra: 1.0, baseValue: 0.0),
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.count, 1);
    });
  });

  group('DaughterInheritanceCalculator.calculate - with son', () {
    test('calculates بالتعصيب when son exists', () {
      final son = SonProcessor(
        heirType: HeirType.son,
        count: 1,
      );

      final state = InheritanceState(
        count: 1,
        heirName: 'البنت',
        extra: 1.0,
        baseValue: 0.0,
        isHeirSingle: true,
        heirsItems: {'الابن': son},
      );

      final processor = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      // extra / (sonsCount * 2 + count) = 1.0 / (1 * 2 + 1) = 1/3
      expect(result.share, closeTo(1 / 3, 0.001));
      expect(result.description, contains('بالتعصيب'));
    });

    test('calculates with multiple sons', () {
      final son1 = SonProcessor(heirType: HeirType.son, count: 2);

      final state = InheritanceState(
        count: 1,
        heirName: 'البنت',
        extra: 1.0,
        baseValue: 0.0,
        isHeirSingle: true,
        heirsItems: {'الابن': son1},
      );

      final processor = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      // 1.0 / (2 * 2 + 1) = 1/5
      expect(result.share, closeTo(1 / 5, 0.001));
    });
  });

  group('DaughterInheritanceCalculator.calculate - without son', () {
    test('single daughter gets 1/2', () {
      final state = InheritanceState(
        count: 1,
        heirName: 'البنت',
        extra: 1.0,
        baseValue: 0.0,
        isHeirSingle: true,
        heirsItems: {},
      );

      final processor = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.half); // 1/2
      expect(result.description, contains('النصف'));
    });

    test('multiple daughters get 2/3', () {
      final state = InheritanceState(
        count: 2,
        heirName: 'البنات',
        extra: 1.0,
        baseValue: 0.0,
        isHeirSingle: false,
        heirsItems: {},
      );

      final processor = DaughterProcessor(
          count: 2,
          state: state,
          heirType: HeirType.daughter
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.twoThirds); // 2/3
      expect(result.description, contains('الثلثان'));
    });

    test('description mentions "في غياب المعصب" for single', () {
      final state = InheritanceState(
          count: 1,
          extra: 1.0,
          heirsItems: {},
          heirName: 'البنت',
          isHeirSingle: true
      );

      final processor = DaughterProcessor(
          count: 1,
          state: state,
          heirType: HeirType.daughter
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.description, contains('غياب المعصب'));
    });
  });

  group('DaughterProcessor - bugs', () {
    test('throws TypeError when state is null', () {
      final processor = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        // state = null
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}