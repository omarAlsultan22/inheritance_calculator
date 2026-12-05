import '../../domain/entities/heir_processor_model.dart';
import '../../domain/entities/inheriting_application.dart';
import '../../domain/entities/rule_application_model.dart';
import '../../constants/numbers/person_count_constants.dart';


class SonProcessor extends HeirProcessor {
  SonProcessor({super.state, super.count, required super.heirType});

  @override
  RuleApplication getResult() {
    return InheritingApplication(
      count: count,
      heirName: heirName,
      share: state!.extra,
      colorIndex: PersonCountConstants.five,
      description: "يرث $heirName بالتعصيب باقي التركة"
    );
  }

  @override
  String get heirName =>
      isSingle ? heirType.heirName : heirType.getPluralName(count);
}