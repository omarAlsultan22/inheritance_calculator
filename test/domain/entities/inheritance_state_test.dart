import 'package:flutter/material.dart';
import '../../fakes/fake_heir_processor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:men/data/models/data_model.dart';
import 'package:men/domain/enums/heir_type.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


void main() {
  late InheritanceState state;

  setUp(() {
    state = InheritanceState(heirsItems: {});
  });

  group('reset', () {
    test('resets all fields to defaults', () {
      // نضع بيانات
      state.isMotherPresent = true;
      state.extra = 0.5;
      state.baseValue = 0.16;
      state.heirsData.add(
        ItemModel(amount: 100, title: 'x', color: const Color(0xFF000000)),
      );
      state.heirsDone['x'] = true;
      state.heirsDetails['x'] = 'y';
      state.heirsItems!['x'] = FakeHeirProcessor();

      state.reset();

      expect(state.isMotherPresent, false);
      expect(state.extra, 1.0);
      expect(state.baseValue, 0.0);
      expect(state.heirsData, isEmpty);
      expect(state.heirsDone, isEmpty);
      expect(state.heirsDetails, isEmpty);
      expect(state.heirsItems, isEmpty);
    });
  });

  group('hasHeir', () {
    test('returns true when heir exists', () {
      state.heirsItems!['الابن'] = FakeHeirProcessor();

      expect(state.hasHeir(HeirType.son), true);
    });

    test('returns false when heir does not exist', () {
      expect(state.hasHeir(HeirType.son), false);
    });
  });

  group('hasBranch', () {
    test('returns true when son exists', () {
      state.heirsItems!['الابن'] = FakeHeirProcessor();

      expect(state.hasBranch(), true);
    });

    test('returns true when daughter exists', () {
      state.heirsItems!['البنت'] = FakeHeirProcessor();

      expect(state.hasBranch(), true);
    });

    test('returns false when neither exists', () {
      state.heirsItems!['الزوج'] = FakeHeirProcessor();

      expect(state.hasBranch(), false);
    });
  });

  group('addHeir', () {
    test('adds heir with count 1 (title = heirName)', () {
      state.addHeir('الزوج', '1/2', 0.5, 0, 1);

      expect(state.heirsData.length, 1);
      expect(state.heirsData.first.title, 'الزوج');
      expect(state.heirsData.first.amount, 0.5);
      expect(state.heirsDone['الزوج'], true);
      expect(state.heirsDetails['الزوج'], '1/2');
    });

    test('adds heir with count > 1 (title = "N من heirName")', () {
      state.addHeir('الابن', 'الباقي', 0.5, 0, 2);

      expect(state.heirsData.first.title, '2 من الابن');
    });

    test('does not add heir twice', () {
      state.addHeir('الزوج', '1/2', 0.5, 0, 1);
      state.addHeir('الزوج', '1/2', 0.5, 0, 1);

      expect(state.heirsData.length, 1);
    });

    test('updates extra when heir is added', () {
      state.extra = 1.0;
      state.addHeir('الزوج', '1/2', 0.5, 0, 1);

      expect(state.extra, 0.5); // 1.0 - 0.5
    });
  });

  group('_updateExtra (via addHeir)', () {
    test('subtracts share from extra', () {
      state.extra = 1.0;
      state.addHeir('الزوج', '1/2', 0.5, 0, 1);

      expect(state.extra, 0.5);
    });

    test('throws TypeError when extra is null (documents bug)', () {
      state.extra = null;

      expect(
            () => state.addHeir('الزوج', '1/2', 0.5, 0, 1),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('addDetails', () {
    test('adds to heirsDetails', () {
      state.addDetails('الزوج', '1/2');

      expect(state.heirsDetails['الزوج'], '1/2');
    });

    test('overwrites existing detail', () {
      state.addDetails('الزوج', '1/2');
      state.addDetails('الزوج', '1');

      expect(state.heirsDetails['الزوج'], '1');
    });
  });

  group('isCount', () {
    test('returns count from heirsItems', () {
      final processor = FakeHeirProcessor();
      processor.count = 3;
      state.heirsItems!['الابن'] = processor;

      expect(state.isCount(HeirType.son), 3);
    });

    test('throws TypeError when heir does not exist (documents bug)', () {
      expect(
            () => state.isCount(HeirType.son),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('markMotherPresent', () {
    test('sets isMotherPresent to true', () {
      state.markMotherPresent();

      expect(state.isMotherPresent, true);
    });
  });

  group('updateExtra', () {
    test('subtracts 0.16 from extra', () {
      state.extra = 1.0;
      state.updateExtra();

      expect(state.extra, closeTo(0.84, 0.001));
    });

    test('throws TypeError when extra is null (documents bug)', () {
      state.extra = null;

      expect(
            () => state.updateExtra(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}