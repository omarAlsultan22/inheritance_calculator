import 'package:men/domain/enums/heir_type.dart';
import '../../domain/entities/blocked_application.dart';
import '../../domain/entities/heir_processor_model.dart';
import '../../domain/entities/inheriting_application.dart';
import '../../domain/entities/rule_application_model.dart';
import '../../domain/entities/inheritance_state_model.dart';
import '../../constants/numbers/person_count_constants.dart';
import 'package:men/data/processors/fatherOrGrandfatherInheritanceCalculator.dart';


class GrandfatherProcessor extends HeirProcessor {
  GrandfatherProcessor({super.state, required super.heirType});

  @override
  RuleApplication getResult() {
    if (shouldBlock(state!)) {
      return BlockedApplication(
          heirName: heirName,
          description: "يحجب $heirName بالأصل الوارث الذي يسبقه وهو الأب"
      );
    }

    final calculator = FatherOrGrandfatherInheritanceCalculator(
        _createContext(),
        heirName: heirName,
        onPressed: ()=> state!.isFatherOrGrandfatherPresent()
    );

    final result = calculator.calculate();

    return InheritingApplication(
        heirName: heirName,
        share: result.share,
        description: result.description,
        colorIndex: PersonCountConstants.one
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
    if (state.hasHeir(HeirType.father)) return true;
    return false;
  }
}