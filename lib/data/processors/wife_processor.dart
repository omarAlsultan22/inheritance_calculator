import '../../domain/entities/heir_processor_model.dart';
import '../../domain/entities/inheriting_application.dart';
import '../../domain/entities/rule_application_model.dart';
import '../../domain/entities/inheritance_state_model.dart';
import '../../constants/numbers/person_count_constants.dart';
import '../../presentation/constants/inheritance_shares.dart';


class WifeProcessor extends HeirProcessor {
  WifeProcessor({super.state, super.count, required super.heirType});

  @override
  RuleApplication getResult() {
    if (shouldBlock(state!)) {
      return InheritingApplication(
          count: count,
          heirName: heirName,
          share: InheritanceShares.oneEighth,
          colorIndex: PersonCountConstants.zero,
          description: "ترث $heirName الثمن في حالة وجود فرع وارث ذكر أو أنثي"
      );
    }

    return InheritingApplication(
        count: count,
        heirName: heirName,
        share: InheritanceShares.quarter,
        colorIndex: PersonCountConstants.zero,
        description: "ترث $heirName الربع في حالة عدم وجود فرع وارث ذكر أو أنثي"
    );
  }

  @override
  String get heirName =>
      isSingle ? heirType.heirName : heirType.getPluralName(count);

  @override
  bool shouldBlock(InheritanceState state) {
    return state.hasBranch();
  }
}