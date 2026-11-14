import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/father_processor.dart';
import 'package:men/data/processors/mother_processor.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';
import 'package:men/data/processors/paternal_grandmother_processor.dart';
import 'package:men/data/processors/maternal_grandmother_processor.dart';


void main() {
  group('PaternalGrandmotherProcessor.heirName', () {
    test('returns heirType.heirName', () {
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الجدة لأب');
    });
  });

  group('PaternalGrandmotherProcessor.shouldBlock', () {
    test('returns true when father exists', () {
      final father = FatherProcessor(heirType: HeirType.father);
      final state = InheritanceState(
        heirsItems: {'الأب': father},
      );
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when mother exists', () {
      final mother = MotherProcessor(heirType: HeirType.mother);
      final state = InheritanceState(
        heirsItems: {'الأم': mother},
      );
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no blocking heirs', () {
      final state = InheritanceState(heirsItems: {});
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('PaternalGrandmotherProcessor.getResult - blocked', () {
    test('returns BlockedApplication when father exists', () {
      final father = FatherProcessor(heirType: HeirType.father);
      final state = InheritanceState(
        heirsItems: {'الأب': father},
      );
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
      expect(result.description, contains('تحجب الجدة لأب'));
    });

    test('returns BlockedApplication when mother exists', () {
      final mother = MotherProcessor(heirType: HeirType.mother);
      final state = InheritanceState(
        heirsItems: {'الأم': mother},
      );
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
    });
  });

  group(
      'PaternalGrandmotherProcessor.getResult - with maternal grandmother', () {
    test('returns 1/32 (thirtySecond) when maternal grandmother exists', () {
      final maternalGrandmother = MaternalGrandmotherProcessor(
        heirType: HeirType.maternalGrandmother,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {'الجدة لأم': maternalGrandmother},
        isMotherPresent: false,
      );
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.thirtySecond); // 1/32
      expect(result.description, contains('السدس'));
    });
  });

  group(
      'PaternalGrandmotherProcessor.getResult - without maternal grandmother', () {
    test('returns 1/6 (sixth) when no maternal grandmother', () {
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.sixth); // 1/6
      expect(result.description, contains('السدس'));
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });

    test('share and description are inconsistent (documents bug)', () {
      final maternalGrandmother = MaternalGrandmotherProcessor(
        heirType: HeirType.maternalGrandmother,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {'الجدة لأم': maternalGrandmother},
        isMotherPresent: false,
      );
      final processor = PaternalGrandmotherProcessor(
        heirType: HeirType.paternalGrandMother,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      // ⚠️ bug: share = 1/32 — لكن description = 'السدس'
      expect(result.share, InheritanceShares.thirtySecond);
      expect(result.description, contains('السدس')); // ← متناقض
    });
  });
}