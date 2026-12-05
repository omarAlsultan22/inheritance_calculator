import '../models/inheritance_result.dart';
import 'package:men/domain/enums/heir_type.dart';
import '../../domain/entities/heir_processor_model.dart';
import '../../domain/entities/inheriting_application.dart';
import '../../domain/entities/rule_application_model.dart';
import '../../domain/entities/inheritance_state_model.dart';
import '../../constants/numbers/person_count_constants.dart';
import '../../presentation/constants/inheritance_shares.dart';


class MotherProcessor extends HeirProcessor {
  MotherProcessor({super.state, required super.heirType});

  static const _blockingHeirs = [
    HeirType.son,
    HeirType.daughter,
    HeirType.fullSister,
    HeirType.sonsSon,
    HeirType.sonsDaughter,
    HeirType.fullBrother,
    HeirType.paternalSister
  ];

  @override
  RuleApplication getResult() {
    if (shouldBlock(state!)) {
      return InheritingApplication(
        heirName: heirName,
        colorIndex: PersonCountConstants.tow,
        share: state!.extra / InheritanceShares.six,
        description: "ترث $heirName السدس في وجود أخوة او فرع وارث ذكر او انثي",
      );
    }
    final calculator = MotherInheritanceCalculator(
        _createContext());
    final result = calculator.calculate();


    return InheritingApplication(
        heirName: heirName,
        share: result.share,
        description: result.description,
        colorIndex: PersonCountConstants.tow
    );
  }

  InheritanceState _createContext() {
    return InheritanceState(
      extra: state!.extra,
      baseValue: state!.baseValue,
      heirsItems: state!.heirsItems,
      fatherIndex: state!.fatherIndex
    );
  }

  @override
  String get heirName => heirType.heirName;

  @override
  bool shouldBlock(InheritanceState state) {
    for (final heir in _blockingHeirs) {
      if (state.hasHeir(heir)) return true;
    }
    return false;
  }
}


class MotherInheritanceCalculator {
  final InheritanceState _context;

  MotherInheritanceCalculator(this._context);

  late final _third = _context.extra / InheritanceShares.three;

  InheritanceResult calculate() {
    if (_hasSpouses()) {
      return CalculateShareRemainingThird();
    }
    return CalculateOneThirdShare();
  }

  bool _hasSpouses() {
    return _context.heirsItems!.containsKey(HeirType.husband.heirName) ||
        _context.heirsItems!.containsKey(HeirType.wife.heirName);
  }

  InheritanceResult CalculateShareRemainingThird() {
    return InheritanceResult(
      share: _third,
      description: "ترث الأم ثلث الباقي في أحد العمرتين مع الأب وأحد الزوجين",
    );
  }

  InheritanceResult CalculateOneThirdShare() {
    return InheritanceResult(
      share: _third,
      description: "ترث الأم الثلث في غياب الفرع الوراث ذكور واناث والأخوة الأشقاء ذكور واناث والأخت لأب",
    );
  }
}