import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/husband_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';


void main() {
  group('HusbandProcessor.heirName', () {
    test('returns heirType.heirName', () {
      final processor = HusbandProcessor(
        heirType: HeirType.husband,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الزوج');
    });
  });

  group('HusbandProcessor.shouldBlock', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(
        heirsItems: {'الابن': son},
      );
      final processor = HusbandProcessor(
        heirType: HeirType.husband,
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
      final state = InheritanceState(
        heirsItems: {'البنت': daughter},
      );
      final processor = HusbandProcessor(
        heirType: HeirType.husband,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no branch', () {
      final state = InheritanceState(heirsItems: {});
      final processor = HusbandProcessor(
        heirType: HeirType.husband,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('HusbandProcessor.getResult - with branch', () {
    test('returns 1/4 (الربع) when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(
        heirsItems: {'الابن': son},
      );
      final processor = HusbandProcessor(
        heirType: HeirType.husband,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.quarter);  // 1/4
      expect(result.description, contains('الربع'));
    });

    test('returns 1/4 (الربع) when daughter exists', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        heirsItems: {'البنت': daughter},
      );
      final processor = HusbandProcessor(
        heirType: HeirType.husband,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.quarter);
    });
  });

  group('HusbandProcessor.getResult - without branch', () {
    test('returns 1/2 (النصف) when no branch', () {
      final state = InheritanceState(heirsItems: {});
      final processor = HusbandProcessor(
        heirType: HeirType.husband,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.hafe);  // 1/2
      expect(result.description, contains('النصف'));
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = HusbandProcessor(
        heirType: HeirType.husband,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}