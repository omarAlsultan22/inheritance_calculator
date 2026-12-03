import 'dart:ui';
import '../models/inheritance_result.dart';
import '../models/inheritance_update.dart';
import 'package:men/domain/enums/heir_type.dart';
import '../../domain/entities/inheritance_state_model.dart';
import '../../presentation/constants/inheritance_shares.dart';
import 'package:men/constants/numbers/person_count_constants.dart';


class FatherOrGrandfatherInheritanceCalculator {
  final VoidCallback onPressed;
  final InheritanceState _context;

  FatherOrGrandfatherInheritanceCalculator(this._context, {required this.onPressed});

  final update = InheritanceUpdate();
  static const tow = PersonCountConstants.tow;

  InheritanceResult calculate() {
    if (_hasMaleDescendant()) {
      return _calculateOneSixthShare();
    }
    return _calculateResidualShare();
  }

  bool _hasMaleDescendant() {
    return _context.heirsItems!.containsKey(HeirType.son.heirName) ||
        _context.heirsItems!.containsKey(HeirType.sonsSon.heirName);
  }

  InheritanceResult _calculateOneSixthShare() {
    return InheritanceResult(
      share: InheritanceShares.sixth,
      description: "يرث الأب السدس في وجود فرع وارث ذكر",
    );
  }

  InheritanceResult _calculateResidualShare() {
    onPressed();
    return InheritanceResult(
      share: InheritanceShares.sixth,
      description: _getResidualDescription(),
    );
  }

  String _getResidualDescription() {
    return _context.baseValue! > 1
        ? "يرث الأب السدس وتعصيب مع وجود فرع وارث أنثى"
        : "يرث الأب بالتعصيب في غياب الفرع الوارث";
  }
}