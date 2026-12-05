import '../entities/inheritance_state_model.dart';


class InheritanceManager {
  static void distribute(InheritanceState state) {
    for (final heirName in state.heirsItemsValues) {
      final isLastItem = heirName == state.heirsItemsValues.last;
      final result = heirName.getResult();
      result.execute(state);
      result.checkLastItem(state, isLastItem);
    }
  }
}


