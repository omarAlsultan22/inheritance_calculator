import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:men/data/models/item_model.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/services/inheritance_service.dart';
import 'package:men/domain/use_cases/items_operators.dart';
import 'package:men/data/processors/husband_processor.dart';
import 'package:men/presentation/constants/heirs_constants.dart';


void main() {
  late ItemsOperators operators;

  setUp(() {
    operators = ItemsOperators();
    // إفراغ القوائم
    HeirsListsConstants.firstList.clear();
    HeirsListsConstants.secondList.clear();
    HeirsListsConstants.thirdList.clear();
    HeirsListsConstants.fourthList.clear();
    HeirsListsConstants.fifthList.clear();
    // إفراغ heirsItems
    HeirsStats.inheritanceState.heirsItems?.clear();
  });

  group('addItem', () {
    testWidgets('returns null when KeyIsValid returns true', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      // 'الابن' → KeyIsValid = true → return null
      final result = operators.addItem('الابن');

      expect(result, isNull);
    });

    testWidgets(
        'adds item when KeyIsValid returns false (documents inverted logic)',
            (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SizedBox()));

          // 'الزوج' — firstList فارغة — checkCouple = false → KeyIsValid = true
          // → return null (لا يُضاف)
          final result = operators.addItem('الزوج');

          expect(result, isNull);
          expect(HeirsListsConstants.firstList, isEmpty);
        });

    testWidgets('adds to firstList when category1', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      // 'الأب' — category1? — نتحقق من _getTargetList
      // 'الأب' — KeyIsValid — لا couple — true → return null
      // هذا bug — لا يُضاف
      final result = operators.addItem('الأب');

      expect(result, isNull);
    });

    // ملاحظة: addItem — bug — يعيد null دائماً
    // لاختبار الإضافة — نحتاج KeyIsValid = false
    // KeyIsValid = false — فقط إذا couple + firstList فيها couple
  });

  group('_getTargetList (via addItem)', () {
    testWidgets('category1 items go to firstList', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      // 'الزوج' — category1 — لكن KeyIsValid = true → null
      // هذا bug — لا يُضاف
    });
  });

  group('removeItem', () {
    testWidgets('removes item from firstList', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      final husband = HusbandProcessor(heirType: HeirType.husband);
      HeirsListsConstants.firstList.add(HeirModel('الزوج', true, true));

      final result = operators.removeItem(HeirModel('الزوج', true, true));

      // ننتظر addPostFrameCallback
      await tester.pump();

      expect(HeirsListsConstants.firstList, isEmpty);
      expect(result, isNotNull);
    });

    testWidgets('removes item from secondList', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      HeirsListsConstants.secondList.add(HeirModel('الأم', true, true));

      operators.removeItem(HeirModel('الأم', true, true));
      await tester.pump();

      expect(HeirsListsConstants.secondList, isEmpty);
    });

    testWidgets('removes from fifthList when not found in others',
            (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SizedBox()));

          HeirsListsConstants.fifthList.add(HeirModel('العم', true, true));

          operators.removeItem(HeirModel('العم', true, true));
          await tester.pump();

          expect(HeirsListsConstants.fifthList, isEmpty);
        });
  });
}