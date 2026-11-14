import 'package:flutter_test/flutter_test.dart';
import '../../fakes/fake_inheritance_state.dart';
import 'package:men/domain/entities/inheriting_application.dart';


void main() {
  group('InheritingApplication.execute', () {
    test('calls addHeir with all properties', () {
      final app = InheritingApplication(
        heirName: 'الزوج',
        description: '1/2',
        share: 0.5,
        colorIndex: 0,
        count: 1,
      );
      final state = FakeInheritanceState();

      app.execute(state);

      expect(state.addHeirCallCount, 1);
      expect(state.lastHeirName, 'الزوج');
      expect(state.lastDescription, '1/2');
      expect(state.lastShare, 0.5);
      expect(state.lastColorIndex, 0);
      expect(state.lastCount, 1);
    });

    test('passes null count correctly', () {
      final app = InheritingApplication(
        heirName: 'الأم',
        description: '1/6',
        share: 1 / 6,
        colorIndex: 2,
        count: null,
      );
      final state = FakeInheritanceState();

      app.execute(state);

      expect(state.lastCount, isNull);
    });

    test('throws TypeError when share is null (documents bug)', () {
      final app = InheritingApplication(
        heirName: 'الابن',
        description: 'الباقي',
        share: null,
        colorIndex: 3,
      );
      final state = FakeInheritanceState();

      expect(
            () => app.execute(state),
        throwsA(isA<TypeError>()),
      );
    });

    test('throws TypeError when colorIndex is null (documents bug)', () {
      final app = InheritingApplication(
        heirName: 'الابن',
        description: 'الباقي',
        share: 0.5,
        colorIndex: null,
      );
      final state = FakeInheritanceState();

      expect(
            () => app.execute(state),
        throwsA(isA<TypeError>()),
      );
    });

    test('passes different values correctly', () {
      final app = InheritingApplication(
        heirName: 'البنت',
        description: '1/2',
        share: 0.5,
        colorIndex: 5,
        count: 2,
      );
      final state = FakeInheritanceState();

      app.execute(state);

      expect(state.lastHeirName, 'البنت');
      expect(state.lastDescription, '1/2');
      expect(state.lastShare, 0.5);
      expect(state.lastColorIndex, 5);
      expect(state.lastCount, 2);
    });
  });
}