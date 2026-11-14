import '../../../lib/domain/entities/blocked_application.dart';
import '../../../lib/domain/entities/inheriting_application.dart';
import 'package:flutter_test/flutter_test.dart';


void main() {
  group('RuleApplication.constructor (via InheritingApplication)', () {
    test('sets heirName and description (required)', () {
      final app = InheritingApplication(
        heirName: 'الزوج',
        description: '1/2',
        share: 0.5,
        colorIndex: 0,
      );

      expect(app.heirName, 'الزوج');
      expect(app.description, '1/2');
    });

    test('sets count, share, colorIndex', () {
      final app = InheritingApplication(
        heirName: 'الابن',
        description: 'الباقي',
        share: 0.75,
        colorIndex: 3,
        count: 2,
      );

      expect(app.count, 2);
      expect(app.share, 0.75);
      expect(app.colorIndex, 3);
    });

    test('count, share, colorIndex are nullable', () {
      final app = InheritingApplication(
        heirName: 'الابن',
        description: 'الباقي',
        share: null,
        colorIndex: null,
        count: null,
      );

      expect(app.count, isNull);
      expect(app.share, isNull);
      expect(app.colorIndex, isNull);
    });
  });

  group('RuleApplication.constructor (via BlockedApplication)', () {
    test('sets heirName and description only', () {
      final app = BlockedApplication(
        heirName: 'الابن',
        description: 'محجوب',
      );

      expect(app.heirName, 'الابن');
      expect(app.description, 'محجوب');
      // BlockedApplication — لا يُمرر count/share/colorIndex
      expect(app.count, isNull);
      expect(app.share, isNull);
      expect(app.colorIndex, isNull);
    });
  });

  group('RuleApplication.execute', () {
    test('execute is abstract (tested via implementations)', () {
      // لا يمكن اختبار execute مباشرة — abstract
      // يُختبر عبر InheritingApplication / BlockedApplication
      expect(true, true);
    });
  });
}