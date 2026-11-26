import '../constants/heirs_constants.dart';
import 'package:cupertino_ui/cupertino_ui.dart';


class ButtonLuck {
  static bool get buttonLuck {
    final _hasItems = HeirsListsConstants.firstList.isNotEmpty ||
        HeirsListsConstants.secondList.isNotEmpty ||
        HeirsListsConstants.thirdList.isNotEmpty ||
        HeirsListsConstants.fourthList.isNotEmpty ||
        HeirsListsConstants.fifthList.isNotEmpty;
    WidgetsBinding.instance.addPostFrameCallback((_) {});
    return _hasItems;
  }
}