import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/father_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/data/processors/sons_son_processor.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/data/processors/grandfather_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/data/processors/sons_daughter_processor.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';
import 'package:men/data/processors/maternal_siblings_processor.dart';


void main() {
  group('MaternalSiblingsProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأخ لأم');
    });

    test('returns plural name when count >= 2', () {
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأخوة لأم');
    });
  });

  group('MaternalSiblingsProcessor.shouldBlock - all 6 blockers', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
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
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when father exists', () {
      final father = FatherProcessor(heirType: HeirType.father);
      final state = InheritanceState(heirsItems: {'الأب': father});
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when grandfather exists', () {
      final grandfather = GrandfatherProcessor(heirType: HeirType.grandfather);
      final state = InheritanceState(heirsItems: {'الجد': grandfather});
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when sonsSon exists', () {
      final sonsSon = SonsSonProcessor(heirType: HeirType.sonsSon, count: 1);
      final state = InheritanceState(heirsItems: {'ابن الابن': sonsSon});
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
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
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no blocking heirs', () {
      final state = InheritanceState(heirsItems: {});
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('MaternalSiblingsProcessor.getResult - blocked', () {
    test('returns BlockedApplication when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
      expect(result.description, contains('يحجب'));
    });
  });

  group('MaternalSiblingsProcessor.getResult - single (1/6)', () {
    test('returns 1/6 when count is 1', () {
      final state = InheritanceState(heirsItems: {});
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneSixth); // 1/6
      expect(result.description, contains('السدس'));
    });
  });

  group('MaternalSiblingsProcessor.getResult - multiple (1/3)', () {
    test('returns 1/3 when count is 2', () {
      final state = InheritanceState(heirsItems: {});
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 2,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneThird); // 1/3
      expect(result.description, contains('الثلث'));
    });

    test('returns 1/3 when count is 3', () {
      final state = InheritanceState(heirsItems: {});
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 3,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneThird);
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = MaternalSiblingsProcessor(
        heirType: HeirType.maternalSiblings,
        count: 1,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}