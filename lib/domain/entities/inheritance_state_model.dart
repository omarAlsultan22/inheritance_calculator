import '../enums/heir_type.dart';
import 'heir_processor_model.dart';
import '../../constants/app_colors.dart';
import '../../data/models/data_model.dart';


class InheritanceState {
  int? count;
  double extra;
  int? fatherIndex;
  String? heirName;
  double? baseValue;
  HeirType? heirType;
  bool? isHeirSingle;
  Map<String, HeirProcessor>? heirsItems;

  InheritanceState({
    this.count,
    this.heirName,
    this.heirType,
    this.heirsItems,
    this.fatherIndex,
    this.extra = 1.0,
    this.isHeirSingle,
    this.baseValue = 0.0,
  });

  final Map<String, String> heirsDetails = {};
  final Map<String, bool> heirsDone = {};
  late List<ItemModel> heirsData = [];

  void reset() {
    extra = 1.0;
    baseValue = 0.0;
    heirsData.clear();
    heirsDone.clear();
    fatherIndex = null;
    heirsItems!.clear();
    heirsDetails.clear();
  }

  Iterable<HeirProcessor> get heirsItemsValues => heirsItems!.values;

  bool hasHeir(HeirType type) => heirsItems!.containsKey(type.heirName);

  bool hasBranch() {
    if (hasHeir(HeirType.daughter) || hasHeir(HeirType.son)) {
      return true;
    };
    if (hasHeir(HeirType.sonsSon) || hasHeir(HeirType.sonsDaughter)) {
      return true;
    }
    return false;
  }

  void addHeir(String heirName, String discription, double share,
      int colorIndex, int? heirsCount) {
    if (!heirsDone.containsKey(heirName)) {
      addDetails(heirName, discription);

      updateExtra(share);

      if (heirsCount != null && heirsCount > 1) {
        heirsData.add(ItemModel(amount: share,
            title: '${heirsCount.toString()} من $heirName',
            color: AppColors.getColor(colorIndex)));
      }
      else {
        heirsData.add(ItemModel(
            amount: share,
            title: heirName,
            color: AppColors.getColor(colorIndex)));
      }
      heirsDone[heirName] = true;
    }
  }

  void isFatherOrGrandfatherPresent() {
    final currentIndex = heirsData.length - 1;
    fatherIndex = currentIndex + 1;
  }

  void updateFatherShare() {
    final index = fatherIndex;
    if (index == null) return;

    final newAmount = heirsData[index].amount + (extra);
    if (newAmount < 0) return;

    heirsData[index] = heirsData[index].copyWith(amount: newAmount);
    updateExtra(extra);
  }

  void updateExtra(double share) {
    var totalShare = extra;
    totalShare = totalShare - share;
    extra = totalShare;
  }

  void addDetails(String heirName, String discription) {
    heirsDetails[heirName] = discription;
  }

  int isCount(HeirType heirType) {
    final heirCount = heirsItems![heirType.heirName]!.count;
    return heirCount;
  }
}