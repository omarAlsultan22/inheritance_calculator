import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/data/processors/son_processor.dart';
import 'package:men/data/processors/wife_processor.dart';
import 'package:men/data/processors/daughter_processor.dart';
import 'package:men/domain/entities/inheriting_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';
import 'package:men/presentation/constants/inheritance_shares.dart';


void main() {
  group('WifeProcessor.heirName', () {
    test('returns singular name when count < 2', () {
      final processor = WifeProcessor(
        heirType: HeirType.wife,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الزوجة');
    });

    test('returns plural name when count >= 2', () {
      final processor = WifeProcessor(
        heirType: HeirType.wife,
        count: 2,
        state: InheritanceState(heirsItems: {}),
      );

      expect(processor.heirName, 'الزوجات');
    });
  });

  group('WifeProcessor.shouldBlock', () {
    test('returns true when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(
        heirsItems: {'الابن': son},
      );
      final processor = WifeProcessor(
        heirType: HeirType.wife,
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
      final state = InheritanceState(
        heirsItems: {'البنت': daughter},
      );
      final processor = WifeProcessor(
        heirType: HeirType.wife,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), true);
    });

    test('returns false when no branch', () {
      final state = InheritanceState(heirsItems: {});
      final processor = WifeProcessor(
        heirType: HeirType.wife,
        count: 1,
        state: state,
      );

      expect(processor.shouldBlock(state), false);
    });
  });

  group('WifeProcessor.getResult - with branch', () {
    test('returns 1/8 (eighth) when son exists', () {
      final son = SonProcessor(heirType: HeirType.son, count: 1);
      final state = InheritanceState(
        heirsItems: {'الابن': son},
      );
      final processor = WifeProcessor(
        heirType: HeirType.wife,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneEighth); // 1/8
      expect(result.description, contains('الثمن'));
    });

    test('returns 1/8 (eighth) when daughter exists', () {
      final daughter = DaughterProcessor(
        heirType: HeirType.daughter,
        count: 1,
        state: InheritanceState(heirsItems: {}),
      );
      final state = InheritanceState(
        heirsItems: {'البنت': daughter},
      );
      final processor = WifeProcessor(
        heirType: HeirType.wife,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.oneEighth);
    });
  });

  group('WifeProcessor.getResult - without branch', () {
    test('returns 1/4 (quarter) when no branch', () {
      final state = InheritanceState(heirsItems: {});
      final processor = WifeProcessor(
        heirType: HeirType.wife,
        count: 1,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.share, InheritanceShares.quarter); // 1/4
      expect(result.description, contains('الربع'));
    });
  });

  group('WifeProcessor.getResult - count', () {
    test('uses count from processor (multiple wives)', () {
      final state = InheritanceState(heirsItems: {});
      final processor = WifeProcessor(
        heirType: HeirType.wife,
        count: 3,
        state: state,
      );

      final result = processor.getResult() as InheritingApplication;

      expect(result.count, 3);
    });
  });

  group('bugs', () {
    test('throws TypeError when state is null', () {
      final processor = WifeProcessor(
        heirType: HeirType.wife,
        count: 1,
      );

      expect(
            () => processor.getResult(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}