import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/entities/blocked_application.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


void main() {
  group('BlockedApplication.execute', () {
    test('adds heirName and description to state.heirsDetails', () {
      final state = InheritanceState(heirsItems: {});
      final blockedApp = BlockedApplication(
        heirName: 'الابن',
        description: 'محجوب بالأب',
      );

      blockedApp.execute(state);

      expect(state.heirsDetails.containsKey('الابن'), true);
      expect(state.heirsDetails['الابن'], 'محجوب بالأب');
    });

    test('preserves existing heirsDetails', () {
      final state = InheritanceState(heirsItems: {});
      state.heirsDetails['الزوج'] = '1/2';
      final blockedApp = BlockedApplication(
        heirName: 'الابن',
        description: 'محجوب',
      );

      blockedApp.execute(state);

      // الزوج — موجود
      expect(state.heirsDetails['الزوج'], '1/2');
      // الابن — أُضيف
      expect(state.heirsDetails['الابن'], 'محجوب');
      expect(state.heirsDetails.length, 2);
    });

    test('overwrites existing heirName', () {
      final state = InheritanceState(heirsItems: {});
      state.heirsDetails['الابن'] = 'قديم';
      final blockedApp = BlockedApplication(
        heirName: 'الابن',
        description: 'جديد',
      );

      blockedApp.execute(state);

      expect(state.heirsDetails['الابن'], 'جديد');
    });

    test('uses correct heirName and description from constructor', () {
      final state = InheritanceState(heirsItems: {});
      final blockedApp = BlockedApplication(
        heirName: 'الأخ الشقيق',
        description: 'محجوب بالابن',
      );

      blockedApp.execute(state);

      expect(state.heirsDetails['الأخ الشقيق'], 'محجوب بالابن');
    });
  });
}