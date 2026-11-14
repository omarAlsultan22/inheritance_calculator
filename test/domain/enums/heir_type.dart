import 'package:flutter_test/flutter_test.dart';
import 'package:men/domain/enums/heir_type.dart';


void main() {
  group('HeirType.getPluralName', () {
    // ===== count == 1 → heirName (singular) =====
    test('returns singular name when count is 1', () {
      expect(HeirType.wife.getPluralName(1), 'الزوجة');
      expect(HeirType.son.getPluralName(1), 'الابن');
      expect(HeirType.husband.getPluralName(1), 'الزوج');
      expect(HeirType.daughter.getPluralName(1), 'البنت');
    });

    // ===== count != 1 → plural from map =====
    test('returns plural name when count > 1', () {
      expect(HeirType.wife.getPluralName(2), 'الزوجات');
      expect(HeirType.son.getPluralName(3), 'الابناء');
      expect(HeirType.daughter.getPluralName(2), 'البنات');
    });

    test('returns plural name when count is 0', () {
      // count == 0 → not 1 → plural
      expect(HeirType.wife.getPluralName(0), 'الزوجات');
      expect(HeirType.son.getPluralName(0), 'الابناء');
    });

    // ===== fallback (not in pluralMap) =====
    test('returns fallback for husband (not in pluralMap)', () {
      // ⚠️ bug: husband — ليس في pluralMap
      expect(HeirType.husband.getPluralName(2), 'الزوج (متعدد)');
    });

    test('returns fallback for father, mother, grandfather', () {
      expect(HeirType.father.getPluralName(2), 'الأب (متعدد)');
      expect(HeirType.mother.getPluralName(2), 'الأم (متعدد)');
      expect(HeirType.grandfather.getPluralName(2), 'الجد (متعدد)');
    });

    test('returns fallback for grandmother types', () {
      expect(HeirType.paternalGrandMother.getPluralName(2), 'الجدة لأب (متعدد)');
      expect(HeirType.maternalGrandmother.getPluralName(2), 'الجدة لأم (متعدد)');
    });

    // ===== all map entries → correct plural =====
    test('all pluralMap entries return correct plural', () {
      expect(HeirType.sonsSon.getPluralName(2), 'ابناء الابن');
      expect(HeirType.sonsDaughter.getPluralName(2), 'بنات الابن');
      expect(HeirType.fullSister.getPluralName(2), 'الأخوات الشقيقات');
      expect(HeirType.paternalSister.getPluralName(2), 'الأخوات لأب');
      expect(HeirType.maternalSiblings.getPluralName(2), 'الأخوة لأم');
      expect(HeirType.fullBrother.getPluralName(2), 'الأخوة الأشقاء');
      expect(HeirType.paternalBrother.getPluralName(2), 'الأخوة لأب');
      expect(HeirType.fullBrothersSon.getPluralName(2), 'ابناء الأخوة الأشقاء');
      expect(HeirType.paternalBrothersSon.getPluralName(2), 'ابناء الأخوة لأب');
      expect(HeirType.fullUncle.getPluralName(2), 'الأعمام الأشقاء');
      expect(HeirType.paternalUncle.getPluralName(2), 'الأعمام لأب');
      expect(HeirType.fullCousin.getPluralName(2), 'أبناء العم الشقيق');
      expect(HeirType.paternalCousin.getPluralName(2), 'أبناء العم لأب');
    });
  });
}