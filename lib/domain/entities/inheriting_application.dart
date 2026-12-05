import 'rule_application_model.dart';
import 'inheritance_state_model.dart';


class InheritingApplication extends RuleApplication {
  InheritingApplication({
    required super.description,
    required super.heirName,
    super.colorIndex,
    super.isLastItem,
    super.count,
    super.share
  });

  @override
  void execute(InheritanceState state) {
    state.addHeir(heirName, description, share!, colorIndex!, count);
  }
}