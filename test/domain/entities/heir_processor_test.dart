import '../../fakes/fake_heir_processor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


void main() {
  group('HeirProcessor.isSingle', () {
    test('returns true when count is 0', () {
      final processor = FakeHeirProcessor();
      processor.count = 0;

      expect(processor.isSingle, true);
    });

    test('returns true when count is 1', () {
      final processor = FakeHeirProcessor();
      processor.count = 1;

      expect(processor.isSingle, true);
    });

    test('returns false when count is 2', () {
      final processor = FakeHeirProcessor();
      processor.count = 2;

      expect(processor.isSingle, false);
    });

    test('returns false when count is 5', () {
      final processor = FakeHeirProcessor();
      processor.count = 5;

      expect(processor.isSingle, false);
    });
  });

  group('HeirProcessor.shouldBlock', () {
    test('returns false by default', () {
      final processor = FakeHeirProcessor();
      final state = InheritanceState(heirsItems: {});

      expect(processor.shouldBlock(state), false);
    });
  });

  group('HeirProcessor.constructor', () {
    test('sets count default 0', () {
      final processor = FakeHeirProcessor();

      expect(processor.count, 0);
    });

    test('sets heirType correctly', () {
      final processor = FakeHeirProcessor();

      expect(processor.heirType, HeirType.son);
    });

    test('state is null by default', () {
      final processor = FakeHeirProcessor();

      expect(processor.state, isNull);
    });
  });
}