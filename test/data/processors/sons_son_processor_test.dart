import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/data/processors/sons_son_processor.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


void main() {
  group('SonsSonProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'ابن الابن');
    });

    test('returns plural name when count >= 2', () {
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'ابناء الابن');
    });
  });

  group('SonsSonProcessor.shouldBlock', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no son', () {
      final state = InheritanceState(heirsItems: {});
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });

    test('returns false when only daughter exists (not blocking)', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(heirsItems: {'البنت': daughter});
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('SonsSonProcessor.getResult - blocked', () {
    test('returns BlockedApplication when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
      expect(result.description, contains('يحجب'));
      expect(result.description, contains('ابن الابن'));
      expect(result.description, contains('الابن'));
    });
  });

  group('SonsSonProcessor.getResult - inheriting', () {
    test('returns InheritingApplication when not blocked', () {
      final state = InheritanceState(
        extra: 0.6,
        heirsItems: {},
      );
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<InheritingApplication>());
      expect(result.description, contains('بالتعصيب'));
    });

    test('uses state.extra as share', () {
      final state = InheritanceState(
        extra: 0.6,
        heirsItems: {},
      );
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, 0.6);
    });

    test('uses count from processor', () {
      final state = InheritanceState(
        extra: 0.6,
        heirsItems: {},
      );
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 3,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.count, 3);
    });

    test('uses heirName from processor (singular)', () {
      final state = InheritanceState(
        extra: 0.6,
        heirsItems: {},
      );
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.heirName, 'ابن الابن');
    });

    test('uses heirName from processor (plural)', () {
      final state = InheritanceState(
        extra: 0.6,
        heirsItems: {},
      );
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 2,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.heirName, 'ابناء الابن');
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = SonsSonProcessor(
        heirType: HeirType.sonsSon,
        count: 1,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}