import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/father_processor.dart';
import 'package:men/data/processors/sons_son_processor.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/data/processors/full_brother_processor.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/data/processors/paternal_brother_processor.dart';


void main() {
  group('PaternalBrotherProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأخ لأب');
    });

    test('returns plural name when count >= 2', () {
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الأخوة لأب');
    });
  });

  group('PaternalBrotherProcessor.shouldBlock - all 4 blockers', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when sonsSon exists', () {
      final sonsSon = SonsSonProcessor(heirType: HeirType.sonsSon, count: 1);
      final state = InheritanceState(heirsItems: {'ابن الابن': sonsSon});
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when father exists', () {
      final father = FatherProcessor(heirType: HeirType.father);
      final state = InheritanceState(heirsItems: {'الأب': father});
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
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
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no blocking heirs', () {
      final state = InheritanceState(heirsItems: {});
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('PaternalBrotherProcessor.getResult - blocked', () {
    test('returns BlockedApplication when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(heirsItems: {'الابن': son});
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
      expect(result.description, contains('يحجب الأخ لأب'));
    });

    test('returns BlockedApplication when fullBrother exists', () {
      final fullBrother = FullBrotherProcessor(
        heirType: HeirType.fullBrother,
        count: 1,
      );
      final state = InheritanceState(heirsItems: {'الأخ الشقيق': fullBrother});
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
    });
  });

  group('PaternalBrotherProcessor.getResult - inheriting', () {
    test('returns InheritingApplication when not blocked', () {
      final state = InheritanceState(
        extra: 0.4,
        heirsItems: {},
      );
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<InheritingApplication>());
      expect(result.description, contains('بالتعصيب'));
    });

    test('uses state.extra as share', () {
      final state = InheritanceState(
        extra: 0.4,
        heirsItems: {},
      );
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, 0.4);
    });

    test('uses count from processor', () {
      final state = InheritanceState(
        extra: 0.4,
        heirsItems: {},
      );
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 3,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.count, 3);
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = PaternalBrotherProcessor(
        heirType: HeirType.paternalBrother,
        count: 1,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}