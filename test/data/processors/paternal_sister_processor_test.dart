import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/father_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/data/processors/full_sister_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/data/processors/paternal_sister_processor.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';
import 'package:men/data/processors/paternal_brother_processor.dart';


void main() {
  group('PaternalSisterProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأخت لأب');
    });

    test('returns plural name when count >= 2', () {
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأخوات لأب');
    });
  });

  group('PaternalSisterProcessor.shouldBlock - blockers', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when father exists', () {
      final father = FatherProcessor(heirType: HeirType.father);
      final state = InheritanceState(heirsItems: {'الأب': father});
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when daughter AND fullSister exist', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final fullSister = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
      );
      final state = InheritanceState(
        heirsItems: {'البنت': daughter, 'الأخت الشقيقة': fullSister},
      );
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no blocking heirs', () {
      final state = InheritanceState(heirsItems: {});
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('PaternalSisterProcessor.getResult - blocked', () {
    test('returns BlockedApplication when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
      expect(result.description, contains('تحجب الأخت لأب'));
    });
  });

  group('PaternalSisterProcessor.getResult - with paternal brother', () {
    test('calculates بالتعصيب when paternal brother exists', () {
      final paternalBrother = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
      );
      final state = InheritanceState(
        count: 1,
        heirName: 'الأخت لأب',
        extra: 1.0,
        baseValue: 0.0,
        isHeirSingle: true,
        heirsItems: {'الأخ لأب': paternalBrother},
      );
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      // extra / (paternalBrotherCount * 2 + count) = 1.0 / (1 * 2 + 1) = 1/3
      expect(result.share, closeTo(1 / 3, 0.001));
      expect(result.description, contains('بالتعصيب'));
    });
  });

  group('PaternalSisterProcessor.getResult - with daughter', () {
    test('calculates 1/6 when daughter exists', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        count: 1,
        heirName: 'الأخت لأب',
        extra: 1.0,
        isHeirSingle: true,
        heirsItems: {'البنت': daughter},
      );
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneSixth);
      expect(result.description, contains('السدس'));
    });
  });

  group('PaternalSisterProcessor.getResult - with full sister', () {
    test('calculates 1/6 when full sister exists', () {
      final fullSister = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
      );
      final state = InheritanceState(
        count: 1,
        heirName: 'الأخت لأب',
        extra: 1.0,
        isHeirSingle: true,
        heirsItems: {'الأخت الشقيقة': fullSister},
      );
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneSixth);
    });
  });

  group('PaternalSisterProcessor.getResult - specified share', () {
    test('single sister gets 1/2', () {
      final state = InheritanceState(
        count: 1,
        heirName: 'الأخت لأب',
        extra: 1.0,
        isHeirSingle: true,
        heirsItems: {},
      );
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.half);
      expect(result.description, contains('النصف'));
    });

    test('multiple sisters get 2/3', () {
      final state = InheritanceState(
        count: 2,
        heirName: 'الأخوات لأب',
        extra: 1.0,
        isHeirSingle: false,
        heirsItems: {},
      );
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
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
      final processor = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}