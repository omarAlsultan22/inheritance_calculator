import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:men/data/models/item_model.dart';
import 'package:men/services/inheritance_service.dart';
import 'package:men/domain/use_cases/update_heir_count.dart';


void main() {
  late UpdateHeirCount updateHeirCount;

  setUp(() {
    updateHeirCount = UpdateHeirCount();
    // إعادة تعيين HeirsStats
    HeirsStats.inheritanceState.reset();
  });

  group('updateItem', () {
    testWidgets('sets isShowing true for fixed items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      final husband = HeirModel('الزوج', true, true);
      husband.isShowing = false;
      updateHeirCount.updateItem(husband);

      await tester.pump();  // ← addPostFrameCallback

      expect(husband.isShowing, true);
    });

    testWidgets('increments totalHeirs for incrementable items',
            (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SizedBox()));

          final son = HeirModel('الابن', true, true);
          son.totalHeirs = 1;
          updateHeirCount.updateItem(son);

          await tester.pump();

          expect(son.totalHeirs, 2);
          expect(son.isShowing, false);
        });

    testWidgets('updates process.count for incrementable items',
            (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SizedBox()));

          final son = HeirModel('الابن', true, true);
          updateHeirCount.updateItem(son);

          await tester.pump();

          final process = HeirsStats.heirsMap['الابن'];
          expect(process!.count, 2);  // ← totalHeirs بعد ++
        });

    testWidgets('toggles isShowing for other items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      final uncle = HeirModel('العم الشقيق', true, true);
      uncle.isShowing = true;
      updateHeirCount.updateItem(uncle);

      await tester.pump();

      expect(uncle.isShowing, false);  // ← toggle
    });

    testWidgets('does nothing when process is null', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      final missing = HeirModel('غير موجود', true, true);
      final originalShowing = missing.isShowing;
      updateHeirCount.updateItem(missing);

      await tester.pump();

      // isShowing — لم يتغير
      expect(missing.isShowing, originalShowing);
    });
  });
}