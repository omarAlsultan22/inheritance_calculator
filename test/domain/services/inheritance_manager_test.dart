import '../../fakes/fake_heir_processor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/services/inheritance_manager.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


void main() {
  group('InheritanceManager.distribute', () {
    test('calls getResult and execute for each heir', () {
      final heir1 = FakeHeirProcessor();
      final heir2 = FakeHeirProcessor();

      final state = InheritanceState(
        heirsItems: {
          'heir1': heir1,
          'heir2': heir2,
        },
      );

      InheritanceManager.distribute(state);

      expect(heir1.getResultCallCount, 1);
      expect(heir1.fakeResult.executeCallCount, 1);
      expect(heir2.getResultCallCount, 1);
      expect(heir2.fakeResult.executeCallCount, 1);
    });

    test('passes the same state to execute for each heir', () {
      final heir1 = FakeHeirProcessor();
      final heir2 = FakeHeirProcessor();

      final state = InheritanceState(
        heirsItems: {
          'heir1': heir1,
          'heir2': heir2,
        },
      );

      InheritanceManager.distribute(state);

      expect(heir1.fakeResult.lastState, same(state));
      expect(heir2.fakeResult.lastState, same(state));
    });

    test('does nothing when heirsItems is empty', () {
      final state = InheritanceState(heirsItems: {});

      expect(() => InheritanceManager.distribute(state), returnsNormally);
    });

    test('throws TypeError when heirsItems is null (documents bug)', () {
      final state = InheritanceState(heirsItems: null);

      expect(
            () => InheritanceManager.distribute(state),
        throwsA(isA<TypeError>()),
      );
    });
  });
}