import 'package:flutter_test/flutter_test.dart';
import 'package:men/data/models/item_model.dart';
import 'package:men/domain/use_cases/check_key.dart';
import 'package:men/presentation/constants/heirs_constants.dart';


void main() {
  setUp(() {
    // إفراغ firstList قبل كل اختبار
    HeirsListsConstants.firstList.clear();
  });

  group('keyNotEmpty', () {
    test('returns true for non-empty string', () {
      expect(CheckKey.keyNotEmpty('الزوج'), true);
    });

    test('returns false for null', () {
      expect(CheckKey.keyNotEmpty(null), false);
    });

    test('returns false for empty string', () {
      expect(CheckKey.keyNotEmpty(''), false);
    });
  });

  group('checkCouple', () {
    test('returns false when key is not couple', () {
      expect(CheckKey.checkCouple('الابن'), false);
    });

    test('returns false when firstList does not contain couple', () {
      expect(CheckKey.checkCouple('الزوج'), false);
      expect(CheckKey.checkCouple('الزوجة'), false);
    });

    test('returns true when firstList contains husband', () {
      HeirsListsConstants.firstList.add(
        HeirModel('الزوج', true, true),  // ← HeirModel بدل HusbandProcessor
      );

      expect(CheckKey.checkCouple('الزوج'), true);
    });

    test('returns true when firstList contains wife', () {
      HeirsListsConstants.firstList.add(
        HeirModel('الزوجة', true, true),  // ← HeirModel بدل WifeProcessor
      );

      expect(CheckKey.checkCouple('الزوجة'), true);
    });

    test('returns false for other keys even if firstList has couple', () {
      HeirsListsConstants.firstList.add(
        HeirModel('الزوج', true, true),
      );

      expect(CheckKey.checkCouple('الابن'), false);
    });
  });

  group('KeyIsValid', () {
    test('returns false for null key', () {
      expect(CheckKey.KeyIsValid(null), false);
    });

    test('returns false for empty key', () {
      expect(CheckKey.KeyIsValid(''), false);
    });

    test('returns true for non-couple key', () {
      expect(CheckKey.KeyIsValid('الابن'), true);
    });

    test('returns true for couple key when firstList is empty', () {
      expect(CheckKey.KeyIsValid('الزوج'), true);
    });

    test('returns false for couple key when firstList has couple', () {
      HeirsListsConstants.firstList.add(
        HeirModel('الزوج', true, true),
      );

      expect(CheckKey.KeyIsValid('الزوج'), false);
    });

    test('returns true for non-couple key when firstList has couple', () {
      HeirsListsConstants.firstList.add(
        HeirModel('الزوج', true, true),
      );

      expect(CheckKey.KeyIsValid('الابن'), true);
    });
  });
}