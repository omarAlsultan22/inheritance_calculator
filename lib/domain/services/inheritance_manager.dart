import '../entities/inheritance_state_model.dart';


class InheritanceManager {
  static void distribute(InheritanceState state) {
    for (final heirName in state.heirsItemsValues) {
      final result = heirName.getResult();
      result.execute(state);
    }
  }
}


