import 'inheritance_state_model.dart';


abstract class RuleApplication {
  final int? count;
  final double? share;
  final int? colorIndex;
  final String heirName;
  final bool isLastItem;
  final String description;

  RuleApplication({
    this.count,
    this.share,
    this.colorIndex,
    required this.heirName,
    this.isLastItem = false,
    required this.description,
  });

  void execute(InheritanceState state);

  void checkLastItem(InheritanceState state, bool isLastItem) {
    if (isLastItem) {
      state.updateFatherShare();
    }
  }
}

