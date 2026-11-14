import 'package:men/domain/enums/heir_type.dart';
import 'package:men/domain/entities/heir_processor_model.dart';
import 'package:men/domain/entities/rule_application_model.dart';
import 'package:men/domain/entities/inheritance_state_model.dart';


class FakeRuleApplication extends RuleApplication {
  int executeCallCount = 0;
  InheritanceState? lastState;

  FakeRuleApplication()
      : super(heirName: 'fake', description: 'fake');

  @override
  void execute(InheritanceState state) {
    executeCallCount++;
    lastState = state;
  }
}

class FakeHeirProcessor extends HeirProcessor {
  final FakeRuleApplication fakeResult;
  int getResultCallCount = 0;

  FakeHeirProcessor({FakeRuleApplication? result})
      : fakeResult = result ?? FakeRuleApplication(),
        super(heirType: HeirType.son);

  @override
  String get heirName => 'fake';

  @override
  RuleApplication getResult() {
    getResultCallCount++;
    return fakeResult;
  }
}