import 'package:men/domain/entities/inheritance_state_model.dart';


class FakeInheritanceState extends InheritanceState {
  int addHeirCallCount = 0;
  String? lastHeirName;
  String? lastDescription;
  double? lastShare;
  int? lastColorIndex;
  int? lastCount;

  FakeInheritanceState({super.heirsItems});

  @override
  void addHeir(String heirName,
      String description,
      double share,
      int colorIndex,
      int? heirsCount,) {
    addHeirCallCount++;
    lastHeirName = heirName;
    lastDescription = description;
    lastShare = share;
    lastColorIndex = colorIndex;
    lastCount = heirsCount;
  }
}