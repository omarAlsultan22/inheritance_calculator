import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/data/processors/sons_son_processor.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/data/processors/sons_daughter_processor.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';


void main() {
  group('SonsDaughterProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'بنت الابن');
    });

    test('returns plural name when count >= 2', () {
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'بنات الابن');
    });
  });

  group('SonsDaughterProcessor.shouldBlock', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no son', () {
      final state = InheritanceState(heirsItems: {});
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });

    test('returns false when only sonsSon exists (not blocking)', () {
      final sonsSon = SonsSonProcessor(heirType: HeirType.sonsSon, count: 1);
      final state = InheritanceState(heirsItems: {'ابن الابن': sonsSon});
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('SonsDaughterProcessor.getResult - blocked', () {
    test('returns BlockedApplication when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
      expect(result.description, contains('تحجب بنت الابن'));
    });
  });

  group('SonsDaughterProcessor.getResult - with sonsSon', () {
    test('calculates بالتعصيب when sonsSon exists', () {
      final sonsSon = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
      );
      final state = InheritanceState(
        count: 1,
        heirName: 'بنت الابن',
        extra: 1.0,
        baseValue: 0.0,
        isHeirSingle: true,
        heirsItems: {'ابن الابن': sonsSon},
      );
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      // extra / (sonsSonCount * 2 + count) = 1.0 / (1 * 2 + 1) = 1/3
      expect(result.share, closeTo(1 / 3, 0.001));
      expect(result.description, contains('بالتعصيب'));
    });
  });

  group('SonsDaughterProcessor.getResult - with daughter', () {
    test('calculates 1/6 when daughter exists', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        count: 1,
        heirName: 'بنت الابن',
        extra: 1.0,
        isHeirSingle: true,
        heirsItems: {'البنت': daughter},
      );
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneSixth);
      expect(result.description, contains('السدس'));
    });
  });

  group('SonsDaughterProcessor.getResult - specified share', () {
    test('single daughter gets 1/2', () {
      final state = InheritanceState(
        count: 1,
        heirName: 'بنت الابن',
        extra: 1.0,
        isHeirSingle: true,
        heirsItems: {},
      );
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.half);
      expect(result.description, contains('النصف'));
    });

    test('multiple daughters get 2/3', () {
      final state = InheritanceState(
        count: 2,
        heirName: 'بنات الابن',
        extra: 1.0,
        isHeirSingle: false,
        heirsItems: {},
      );
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 2,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.twoThirds);
      expect(result.description, contains('الثلثين'));
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}