import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/father_processor.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/data/processors/grandfather_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


void main() {
  group('GrandfatherProcessor.heirName', () {
    test('returns heirType.heirName', () {
      final processor = GrandfatherProcessor(
        heirType: HeirType.grandfather,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الجد');
    });
  });

  group('GrandfatherProcessor.shouldBlock', () {
    test('returns true when father exists', () {
      final father = FatherProcessor(heirType: HeirType.father);
      final state = InheritanceState(
        heirsItems: {'الأب': father},
      );
      final processor = GrandfatherProcessor(
        heirType: HeirType.grandfather,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no father', () {
      final state = InheritanceState(heirsItems: {});
      final processor = GrandfatherProcessor(
        heirType: HeirType.grandfather,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });

    test('returns false when only son exists (not blocking)', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(
        heirsItems: {'الابن': son},
      );
      final processor = GrandfatherProcessor(
        heirType: HeirType.grandfather,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('GrandfatherProcessor.getResult - blocked', () {
    test('returns BlockedApplication when father exists', () {
      final father = FatherProcessor(heirType: HeirType.father);
      final state = InheritanceState(
        heirsItems: {'الأب': father},
      );
      final processor = GrandfatherProcessor(
        heirType: HeirType.grandfather,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
      expect(result.description, contains('يحجب'));
      expect(result.description, contains('الأب'));
    });
  });

  group('GrandfatherProcessor.getResult - inheriting', () {
    test('returns InheritingApplication when not blocked', () {
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final processor = GrandfatherProcessor(
        heirType: HeirType.grandfather,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<InheritingApplication>());
      expect(result.heirName, 'الجد');
    });

    test('uses FatherOrGrandfatherInheritanceCalculator result', () {
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final processor = GrandfatherProcessor(
        heirType: HeirType.grandfather,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, isNotNull);
      expect(result.description, isNotEmpty);
    });
  });

  group('GrandfatherProcessor._applyUpdates (via getResult)', () {
    test('calls updateExtra when extraAdjustment != 0', () {
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final processor = GrandfatherProcessor(
        heirType: HeirType.grandfather,
        state: state,
      );

      processor.getResult();

      // updateExtra — extra = extra - 0.16
      // (إذا update.extraAdjustment != 0)
      expect(state.extra, lessThanOrEqualTo(1.0));
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = GrandfatherProcessor(
        heirType: HeirType.grandfather,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}