import '../../data/models/data_model.dart';


class DistributionSharesState {
  final List<ItemModel> heirsData;
  final Map<String, String> heirsDetails;

  const DistributionSharesState({
    this.heirsData = const [],
    this.heirsDetails = const {}
  });

  factory DistributionSharesState.initial(){
    return const DistributionSharesState(
        heirsData: [],
        heirsDetails: {}
    );
  }
}
