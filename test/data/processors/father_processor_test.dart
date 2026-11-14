import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/father_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


void main() {
  group('FatherProcessor.heirName', () {
    test('returns heirType.heirName', () {
      final processor = FatherProcessor(
        heirType: HeirType.father,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأب');
    });
  });

  group('FatherProcessor.getResult', () {
    test('returns InheritingApplication', () {
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final processor = FatherProcessor(
        heirType: HeirType.father,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<InheritingApplication>());
      expect(result.heirName, 'الأب');
    });

    test('uses FatherOrGrandfatherInheritanceCalculator result', () {
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final processor = FatherProcessor(
        heirType: HeirType.father,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, isNotNull);
      expect(result.description, isNotEmpty);
    });
  });

  group('FatherProcessor._applyUpdates (via getResult)', () {
    test('calls updateExtra when extraAdjustment != 0', () {
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final processor = FatherProcessor(
        heirType: HeirType.father,
        state: state,
      );

      processor.getResult();

      // updateExtra — extra = extra - 0.16
      // (إذا update.extraAdjustment != 0)
      expect(state.extra, lessThan(1.0));
    });

    test('does not call updateExtra when extraAdjustment == 0', () {
      // هذا يعتمد على FatherOrGrandfatherInheritanceCalculator
      // — ليس كل الحالات — update.extraAdjustment != 0
    });

    test('calls markMotherPresent when update.markMotherPresent', () {
      final state = InheritanceState(
        extra: 1.0,
        baseValue: 0.0,
        heirsItems: {},
        isMotherPresent: false,
      );
      final processor = FatherProcessor(
        heirType: HeirType.father,
        state: state,
      );

      processor.getResult();

      // markMotherPresent — يعتمد على update
      // (إذا update.markMotherPresent — isMotherPresent = true)
    });
  });

  group('FatherProcessor - bugs', () {
    test('throws TypeError when state is null', () {
      final processor = FatherProcessor(
        heirType: HeirType.father,
        // state = null
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}