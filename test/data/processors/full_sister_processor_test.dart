import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/father_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/data/processors/sons_son_processor.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/data/processors/full_sister_processor.dart';
import 'package:men/data/processors/grandfather_processor.dart';
import 'package:men/data/processors/full_brother_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';


void main() {
  group('FullSisterProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأخت الشقيقة');
    });

    test('returns plural name when count >= 2', () {
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأخوات الشقيقات');
    });
  });

  group('FullSisterProcessor.shouldBlock - all blockers', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when sonsSon exists', () {
      final sonsSon = SonsSonProcessor(heirType: HeirType.sonsSon, count: 1);
      final state = InheritanceState(heirsItems: {'ابن الابن': sonsSon});
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when father exists', () {
      final father = FatherProcessor(heirType: HeirType.father);
      final state = InheritanceState(heirsItems: {'الأب': father});
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when grandfather exists', () {
      final grandfather = GrandfatherProcessor(heirType: HeirType.grandfather);
      final state = InheritanceState(heirsItems: {'الجد': grandfather});
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no blocking heirs', () {
      final state = InheritanceState(heirsItems: {});
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('FullSisterProcessor.getResult - blocked', () {
    test('returns BlockedApplication when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
      expect(result.description, contains('تحجب'));
    });
  });

  group('FullSisterProcessor.getResult - with full brother', () {
    test('calculates بالتعصيب when full brother exists', () {
      final fullBrother = FullBrotherProcessor(
        heirType: HeirType.fullBrother,
        count: 1,
      );
      final state = InheritanceState(
        count: 1,
        heirName: 'الأخت الشقيقة',
        extra: 1.0,
        baseValue: 0.0,
        isHeirSingle: true,
        heirsItems: {'الأخ الشقيق': fullBrother},
      );
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      // extra / (fullBrotherCount * 2 + count) = 1.0 / (1 * 2 + 1) = 1/3
      expect(result.share, closeTo(1 / 3, 0.001));
      expect(result.description, contains('بالتعصيب'));
    });
  });

  group('FullSisterProcessor.getResult - with daughter', () {
    test('calculates 1/6 when daughter exists', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        count: 1,
        heirName: 'الأخت الشقيقة',
        extra: 1.0,
        baseValue: 0.0,
        isHeirSingle: true,
        heirsItems: {'البنت': daughter},
      );
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneSixth); // 1/6
      expect(result.description, contains('السدس'));
    });

    test('calculates 1/6 when sonsDaughter exists', () {
      final sonsDaughter = DaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        count: 1,
        heirName: 'الأخت الشقيقة',
        extra: 1.0,
        isHeirSingle: true,
        heirsItems: {'بنت الابن': sonsDaughter},
      );
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneSixth);
    });
  });

  group('FullSisterProcessor.getResult - specified share', () {
    test('single sister gets 1/2', () {
      final state = InheritanceState(
        count: 1,
        heirName: 'الأخت الشقيقة',
        extra: 1.0,
        isHeirSingle: true,
        heirsItems: {},
      );
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.half); // 1/2
      expect(result.description, contains('النصف'));
    });

    test('multiple sisters get 2/3', () {
      final state = InheritanceState(
        count: 2,
        heirName: 'الأخوات الشقيقات',
        extra: 1.0,
        isHeirSingle: false,
        heirsItems: {},
      );
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 2,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.twoThirds); // 2/3
      expect(result.description, contains('الثلثين'));
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}