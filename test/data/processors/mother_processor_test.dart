import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/wife_processor.dart';
import 'package:men/data/processors/mother_processor.dart';
import 'package:men/data/processors/husband_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/data/processors/sons_son_processor.dart';
import 'package:men/data/processors/full_sister_processor.dart';
import 'package:men/data/processors/full_brother_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/data/processors/sons_daughter_processor.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';
import 'package:men/data/processors/paternal_sister_processor.dart';


void main() {
  group('MotherProcessor.heirName', () {
    test('returns heirType.heirName', () {
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأم');
    });
  });

  group('MotherProcessor.shouldBlock - all 7 blockers', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when daughter exists', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(heirsItems: {'البنت': daughter});
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when fullSister exists', () {
      final fullSister = FullSisterProcessor(
        heirType: HeirType.fullSister,
        count: 1,
      );
      final state = InheritanceState(heirsItems: {'الأخت الشقيقة': fullSister});
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when fullBrother exists', () {
      final fullBrother = FullBrotherProcessor(
        heirType: HeirType.fullBrother,
        count: 1,
      );
      final state = InheritanceState(heirsItems: {'الأخ الشقيق': fullBrother});
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when paternalSister exists', () {
      final paternalSister = PaternalSisterProcessor(
        heirType: HeirType.paternalSister,
        count: 1,
      );
      final state = InheritanceState(heirsItems: {'الأخت لأب': paternalSister});
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when sonsSon exists', () {
      final sonsSon = SonsSonProcessor(heirType: HeirType.sonsSon, count: 1);
      final state = InheritanceState(heirsItems: {'ابن الابن': sonsSon});
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when sonsDaughter exists', () {
      final sonsDaughter = SonsDaughterProcessor(
        heirType: HeirType.sonsDaughter,
        count: 1,
      );
      final state = InheritanceState(heirsItems: {'بنت الابن': sonsDaughter});
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no blocking heirs', () {
      final state = InheritanceState(heirsItems: {});
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('MotherProcessor.getResult - blocked (1/6)', () {
    test('returns 1/6 when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(
        extra: 1.0,
        heirsItems: {'الابن': son},
      );
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.sixth); // 1/6
      expect(result.description, contains('السدس'));
    });
  });

  group('MotherProcessor.getResult - with spouses (extra / 3)', () {
    test('returns extra / 3 when husband exists', () {
      final husband = HusbandProcessor(
        heirType: HeirType.husband,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        extra: 0.75,
        baseValue: 0.0,
        heirsItems: {'الزوج': husband},
        isMotherPresent: false,
      );
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      // 0.75 / 3 = 0.25
      expect(result.share, closeTo(0.25, 0.001));
      expect(result.description, contains('ثلث الباقي'));
    });

    test('returns extra / 3 when wife exists', () {
      final wife = WifeProcessor(
        heirType: HeirType.wife,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        extra: 0.75,
        baseValue: 0.0,
        heirsItems: {'الزوجة': wife},
        isMotherPresent: false,
      );
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, closeTo(0.25, 0.001));
    });
  });

  group('MotherProcessor.getResult - without spouses (1/3)', () {
    test('returns 1/3 when no spouses', () {
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final processor = MotherProcessor(
        heirType: HeirType.mother,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.third); // 1/3
      expect(result.description, contains('الثلث'));
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = MotherProcessor(
        heirType: HeirType.mother,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}