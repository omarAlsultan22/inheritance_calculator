import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:men/data/models/data_model.dart';
import 'package:men/domain/use_cases/rest_the_extra.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


void main() {
  late RestTheExtra restTheExtra;

  setUp(() {
    restTheExtra = RestTheExtra();
  });

  group('calcTheRest', () {
    test('adds الباقي when extra != 0', () {
      final state = InheritanceState(
        heirsItems: {},
        extra: 25.0,
      );
      state.heirsData.add(
        ItemModel(amount: 50, title: 'الزوج', color: const Color(0xFF000000)),
      );
      state.heirsDetails['الزوج'] = '1/2';

      final result = restTheExtra.calcTheRest(state);

      expect(result.heirsData!.length, 2);
      expect(result.heirsData!.last.title, 'الباقي');
      expect(result.heirsData!.last.amount, 25.0);
    });

    test('adds heirsDetails for الباقي', () {
      final state = InheritanceState(
        heirsItems: {},
        extra: 10.0,
      );

      final result = restTheExtra.calcTheRest(state);

      expect(result.heirsDetails!.containsKey('الباقي'), true);
      expect(result.heirsDetails!['الباقي'], contains('يقسم الباقي'));
    });

    test('preserves existing heirsData and heirsDetails', () {
      final state = InheritanceState(
        heirsItems: {},
        extra: 25.0,
      );
      state.heirsData.add(
        ItemModel(amount: 50, title: 'الزوج', color: const Color(0xFF000000)),
      );
      state.heirsDetails['الزوج'] = '1/2';

      final result = restTheExtra.calcTheRest(state);

      expect(result.heirsData!.length, 2);
      expect(result.heirsData!.first.title, 'الزوج');
      expect(result.heirsDetails!.length, 2);
      expect(result.heirsDetails!['الزوج'], '1/2');
    });

    test('returns original data when extra == 0', () {
      final state = InheritanceState(
        heirsItems: {},
        extra: 0.0,
      );
      state.heirsData.add(
        ItemModel(amount: 100, title: 'الزوج', color: const Color(0xFF000000)),
      );
      state.heirsDetails['الزوج'] = '1';

      final result = restTheExtra.calcTheRest(state);

      expect(result.heirsData!.length, 1);
      expect(result.heirsData!.first.title, 'الزوج');
      expect(result.heirsDetails!.containsKey('الباقي'), false);
    });

    test('throws TypeError when extra is null (documents bug)', () {
      final state = InheritanceState(
        heirsItems: {},
        extra: null, // ← null
      );

      // ← extra! — TypeError
      expect(
            () => restTheExtra.calcTheRest(state),
        throwsA(isA<TypeError>()),
      );
    });

    test('uses correct color for الباقي', () {
      final state = InheritanceState(
        heirsItems: {},
        extra: 10.0,
      );

      final result = restTheExtra.calcTheRest(state);

      expect(result.heirsData!.last.color, const Color(0xFF388E3C));
    });
  });
}