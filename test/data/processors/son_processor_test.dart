import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


void main() {
  group('SonProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = SonProcessor(
        heirType: HeirType.son,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الابن');
    });

    test('returns plural name when count >= 2', () {
      final processor = SonProcessor(
        heirType: HeirType.son,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الابناء');
    });

    test('returns plural name when count is 3', () {
      final processor = SonProcessor(
        heirType: HeirType.son,
        count: 3,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الابناء');
    });
  });

  group('SonProcessor.getResult', () {
    test('returns InheritingApplication with state.extra as share', () {
      final state = InheritanceState(
        extra: 0.5,
        heirsItems: {},
      );
      final processor = SonProcessor(
        heirType: HeirType.son,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, 0.5);
      expect(result.description, contains('بالتعصيب'));
    });

    test('uses count from processor', () {
      final state = InheritanceState(
        extra: 0.5,
        heirsItems: {},
      );
      final processor = SonProcessor(
        heirType: HeirType.son,
        count: 3,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.count, 3);
    });

    test('uses heirName from processor (singular)', () {
      final state = InheritanceState(
        extra: 0.5,
        heirsItems: {},
      );
      final processor = SonProcessor(
        heirType: HeirType.son,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.heirName, 'الابن');
    });

    test('uses heirName from processor (plural)', () {
      final state = InheritanceState(
        extra: 0.5,
        heirsItems: {},
      );
      final processor = SonProcessor(
        heirType: HeirType.son,
        count: 2,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.heirName, 'الابناء');
    });

    test('uses state.extra as share (0.0)', () {
      final state = InheritanceState(
        extra: 0.0,
        heirsItems: {},
      );
      final processor = SonProcessor(
        heirType: HeirType.son,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, 0.0);
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = SonProcessor(
        heirType: HeirType.son,
        count: 1,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}