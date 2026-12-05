import '../../constants/numbers/person_count_constants.dart';
import '../../domain/entities/inheritance_state_model.dart';
import '../../domain/entities/rule_application_model.dart';
import '../../domain/entities/inheriting_application.dart';
import '../../domain/entities/heir_processor_model.dart';
import '../../domain/entities/blocked_application.dart';
import '../../domain/enums/heir_type.dart';


class SonsSonProcessor extends HeirProcessor{
  SonsSonProcessor({super.state, super.count, required super.heirType});

  @override
  RuleApplication getResult() {
    if (shouldBlock(state!)) {
      return BlockedApplication(
          heirName: heirName,
          description: "يحجب $heirName بحضور الابن"
      );
    }

    return InheritingApplication(
      count: count,
      heirName: heirName,
      share: state!.extra,
      colorIndex: PersonCountConstants.five,
      description: "يرث $heirName بالتعصيب باقي التركة"
    );
  }

  @override
  String get heirName => isSingle ? heirType.heirName : heirType.getPluralName(count);

  @override
  bool shouldBlock(InheritanceState state) {
    if (state.hasHeir(HeirType.son)) return true;
    return false;
  }
}