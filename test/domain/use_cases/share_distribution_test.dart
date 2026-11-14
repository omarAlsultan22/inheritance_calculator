import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:men/data/models/data_model.dart';
import 'package:men/data/models/item_model.dart';
import 'package:men/services/inheritance_service.dart';
import 'package:men/domain/use_cases/share_distribution.dart';
import 'package:men/presentation/constants/heirs_constants.dart';


void main() {
  late ShareDistribution shareDistribution;

  setUp(() {
    shareDistribution = ShareDistribution();
    HeirsStats.inheritanceState.reset();
    HeirsListsConstants.firstList.clear();
    HeirsListsConstants.secondList.clear();
    HeirsListsConstants.thirdList.clear();
    HeirsListsConstants.fourthList.clear();
    HeirsListsConstants.fifthList.clear();
  });

  group('shareDistribution', () {
    test('resets inheritanceState before distribution', () {
      HeirsStats.inheritanceState.heirsData.add(
        ItemModel(amount: 100, title: 'قديم', color: const Color(0xFF000000)),
      );

      shareDistribution.shareDistribution();

      expect(HeirsStats.inheritanceState.heirsData, isEmpty);
    });

    test('processes multiList items', () {
      HeirsListsConstants.firstList.add(
        HeirModel('الزوج', true, true),  // ← totalHeirs = 1 (default)
      );

      shareDistribution.shareDistribution();

      expect(
        HeirsStats.inheritanceState.heirsItems!.containsKey('الزوج'),
        true,
      );
    });

    test('returns inheritanceState', () {
      final result = shareDistribution.shareDistribution();

      expect(result, same(HeirsStats.inheritanceState));
    });

    test('sets count from totalHeirs', () {
      final wife = HeirModel('الزوجة', true, true);
      wife.totalHeirs = 2;  // ← تعيين بعد البناء
      HeirsListsConstants.firstList.add(wife);

      shareDistribution.shareDistribution();

      final process = HeirsStats.inheritanceState.heirsItems!['الزوجة'];
      expect(process!.count, 2);
    });

    test('handles empty multiList', () {
      final result = shareDistribution.shareDistribution();

      expect(result.heirsData, isEmpty);
      expect(result.heirsItems, isEmpty);
    });

    test('throws TypeError when heirName not in heirsMap (documents bug)', () {
      HeirsListsConstants.firstList.add(
        HeirModel('غير موجود', true, true),  // ← totalHeirs = 1 (default)
      );

      expect(
            () => shareDistribution.shareDistribution(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}