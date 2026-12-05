import 'package:men/domain/enums/heir_type.dart';
import '../../domain/entities/blocked_application.dart';
import '../../domain/entities/heir_processor_model.dart';
import '../../domain/entities/inheriting_application.dart';
import '../../domain/entities/rule_application_model.dart';
import '../../domain/entities/inheritance_state_model.dart';
import '../../constants/numbers/person_count_constants.dart';
import '../../presentation/constants/inheritance_shares.dart';


class MaternalSiblingsProcessor extends HeirProcessor {
  MaternalSiblingsProcessor(
      {super.state, super.count, required super.heirType});

  static const _blockingHeirs = [
    HeirType.son, HeirType.daughter, HeirType.father,
    HeirType.grandfather, HeirType.sonsSon,
    HeirType.sonsDaughter
  ];

  @override
  RuleApplication getResult() {
    if (shouldBlock(state!)) {
      return BlockedApplication(
          heirName: heirName,
          description: "يحجب $heirName في حضور الابن أو ابن الابن أو البنت أو بنت الابن أو الأب أو الجد"
      );
    }

    final share = isSingle ? state!.extra / InheritanceShares.six : state!
        .extra / InheritanceShares.three;
    final description = isSingle
        ? "يرث $heirName السدس في حالة عدم أصل أو فرع وارث"
        : "يرث $heirName الثلث في حالة عدم أصل أو فرع وارث";

    return InheritingApplication(
      share: share,
      count: count,
      heirName: heirName,
      description: description,
      colorIndex: PersonCountConstants.four,
    );
  }

  @override
  String get heirName =>
      isSingle ? heirType.heirName : heirType.getPluralName(count);

  @override
  bool shouldBlock(InheritanceState state) {
    for (final heir in _blockingHeirs) {
      if (state.hasHeir(heir)) return true;
    }
    return false;
  }
}