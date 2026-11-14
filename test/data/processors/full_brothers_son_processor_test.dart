import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/father_processor.dart';
import 'package:men/data/processors/sons_son_processor.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/data/processors/full_brother_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/data/processors/full_brothers_son_processor.dart';


void main() {
  group('FullBrothersSonProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'ابن الأخ الشقيق');
    });

    test('returns plural name when count >= 2', () {
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'ابناء الأخوة الأشقاء');
    });
  });

  group('FullBrothersSonProcessor.shouldBlock', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(
        heirsItems: {'الابن': son},
      );
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when sonsSon exists', () {
      final sonsSon = SonsSonProcessor(heirType: HeirType.sonsSon, count: 1);
      final state = InheritanceState(
        heirsItems: {'ابن الابن': sonsSon},
      );
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns true when father exists', () {
      final father = FatherProcessor(heirType: HeirType.father);
      final state = InheritanceState(
        heirsItems: {'الأب': father},
      );
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when fullBrother exists (documents bug)', () {
      // ⚠️ bug: fullBrother — يجب أن يحجب ابن الأخ — لكنه ليس في _blockingHeirs
      final fullBrother = FullBrotherProcessor(
        heirType: HeirType.fullBrother,
        count: 1,
      );
      final state = InheritanceState(
        heirsItems: {'الأخ الشقيق': fullBrother},
      );
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
        state: state,
      );

      // bug: false — يجب أن يكون true (الأخ الشقيق يحجب ابن الأخ)
      expect(processor.shouldBlock(state), false);
    });

    test('returns false when no blocking heirs', () {
      final state = InheritanceState(heirsItems: {});
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('FullBrothersSonProcessor.getResult - blocked', () {
    test('returns BlockedApplication when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(
        heirsItems: {'الابن': son},
      );
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<BlockedApplication>());
      expect(result.description, contains('يحجب ابن الأخ الشقيق'));
    });
  });

  group('FullBrothersSonProcessor.getResult - inheriting', () {
    test('returns InheritingApplication when not blocked', () {
      final state = InheritanceState(
        extra: 0.3,
        heirsItems: {},
      );
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
        state: state,
      );

      final result = processor.getResult();

      expect(result, isA<InheritingApplication>());
      expect(result.description, contains('بالتعصيب'));
    });

    test('uses state.extra as share', () {
      final state = InheritanceState(
        extra: 0.3,
        heirsItems: {},
      );
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, 0.3);
    });

    test('uses count from processor', () {
      final state = InheritanceState(
        extra: 0.3,
        heirsItems: {},
      );
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 2,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.count, 2);
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = FullBrothersSonProcessor(
        heirType: HeirType.fullBrothersSon,
        count: 1,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}