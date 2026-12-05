import 'dart:ui';
import '../models/inheritance_result.dart';
import '../models/inheritance_update.dart';
import 'package:men/domain/enums/heir_type.dart';
import '../../domain/entities/inheritance_state_model.dart';
import '../../presentation/constants/inheritance_shares.dart';


class FatherOrGrandfatherInheritanceCalculator {
  final String heirName;
  final VoidCallback onPressed;
  final InheritanceState _context;

  FatherOrGrandfatherInheritanceCalculator(this._context,
      {
        required this.heirName,
        required this.onPressed
      });

  final update = InheritanceUpdate();
  late final _sixth = _context.extra / InheritanceShares.six;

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
      share: _sixth,
      description: " يرث $heirName السدس في وجود فرع وارث ذكر ",
    );
  }

  InheritanceResult _calculateResidualShare() {
    onPressed();
    return InheritanceResult(
      share: _sixth,
      description: _getResidualDescription(),
    );
  }

  String _getResidualDescription() {
    return _hasDaughter() || _hasSonsDaughter()
        ? "يرث الأب السدس وتعصيب مع وجود فرع وارث أنثى" :
    "يرث الأب بالتعصيب في غياب الفرع الوارث";
  }

  bool _hasDaughter() {
    return _context.heirsItems!.containsKey(HeirType.daughter.heirName);
  }

  bool _hasSonsDaughter() {
    return _context.heirsItems!.containsKey(HeirType.sonsDaughter.heirName);
  }
}