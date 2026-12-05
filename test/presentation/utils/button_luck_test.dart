import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:men/data/models/item_model.dart';
import 'package:men/presentation/utils/button_luck.dart';
import 'package:men/presentation/constants/heirs_constants.dart';


void main() {
  setUp(() {
    // إفراغ القوائم قبل كل اختبار
    HeirsListsConstants.firstList.clear();
    HeirsListsConstants.secondList.clear();
    HeirsListsConstants.thirdList.clear();
    HeirsListsConstants.fourthList.clear();
    HeirsListsConstants.fifthList.clear();
  });

  group('buttonLuck', () {
    testWidgets('returns false when all lists are empty', (tester) async {
      // نضبط WidgetsBinding — لأن addPostFrameCallback يحتاجها
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      expect(ButtonLuck.buttonLuck, false);
    });

    testWidgets('returns true when firstList has items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      HeirsListsConstants.firstList.add(
        HeirModel('الزوج', true, true),
      );

      expect(ButtonLuck.buttonLuck, true);
    });

    testWidgets('returns true when secondList has items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      HeirsListsConstants.secondList.add(
        HeirModel('الأب', true, true),
      );

      expect(ButtonLuck.buttonLuck, true);
    });

    testWidgets('returns true when thirdList has items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      HeirsListsConstants.thirdList.add(
        HeirModel('الأم', true, true),
      );

      expect(ButtonLuck.buttonLuck, true);
    });

    testWidgets('returns true when fourthList has items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      HeirsListsConstants.fourthList.add(
        HeirModel('البنت', true, true),
      );

      expect(ButtonLuck.buttonLuck, true);
    });

    testWidgets('returns true when fifthList has items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      HeirsListsConstants.fifthList.add(
        HeirModel('العم الشقيق', true, true),
      );

      expect(ButtonLuck.buttonLuck, true);
    });

    testWidgets('returns true when multiple lists have items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      HeirsListsConstants.firstList.add(HeirModel('الزوج', true, true));
      HeirsListsConstants.thirdList.add(HeirModel('الأم', true, true));

      expect(ButtonLuck.buttonLuck, true);
    });

    testWidgets('returns true when all lists have items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      HeirsListsConstants.firstList.add(HeirModel('الزوج', true, true));
      HeirsListsConstants.secondList.add(HeirModel('الأب', true, true));
      HeirsListsConstants.thirdList.add(HeirModel('الأم', true, true));
      HeirsListsConstants.fourthList.add(HeirModel('البنت', true, true));
      HeirsListsConstants.fifthList.add(HeirModel('العم الشقيق', true, true));

      expect(ButtonLuck.buttonLuck, true);
    });

    testWidgets('returns false after clearing all lists', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      // نضيف ثم نمسح
      HeirsListsConstants.firstList.add(HeirModel('الزوج', true, true));
      expect(ButtonLuck.buttonLuck, true);

      HeirsListsConstants.firstList.clear();
      expect(ButtonLuck.buttonLuck, false);
    });

    testWidgets('checks all 5 lists (documents OR logic)', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      // نضيف في كل قائمة على حدة — يجب أن يعيد true
      for (final list in [
        HeirsListsConstants.firstList,
        HeirsListsConstants.secondList,
        HeirsListsConstants.thirdList,
        HeirsListsConstants.fourthList,
        HeirsListsConstants.fifthList,
      ]) {
        list.clear();
      }

      // فقط firstList
      HeirsListsConstants.firstList.add(HeirModel('الزوج', true, true));
      expect(ButtonLuck.buttonLuck, true);

      // فقط fifthList
      HeirsListsConstants.firstList.clear();
      HeirsListsConstants.fifthList.add(HeirModel('العم الشقيق', true, true));
      expect(ButtonLuck.buttonLuck, true);
    });
  });
}