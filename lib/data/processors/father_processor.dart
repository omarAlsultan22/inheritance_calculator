import '../../domain/entities/heir_processor_model.dart';
import '../../domain/entities/inheriting_application.dart';
import '../../domain/entities/rule_application_model.dart';
import '../../domain/entities/inheritance_state_model.dart';
import '../../constants/numbers/person_count_constants.dart';
import 'package:men/data/processors/fatherOrGrandfatherInheritanceCalculator.dart';


class FatherProcessor extends HeirProcessor {
  FatherProcessor({super.state, required super.heirType});

  @override
  RuleApplication getResult() {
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
}