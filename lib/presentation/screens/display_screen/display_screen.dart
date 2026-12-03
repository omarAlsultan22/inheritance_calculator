import 'widgets/animation_managers.dart';
import '../../layouts/display_layout.dart';
import '../../../data/models/data_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/distribution_shares_cubit.dart';
import 'package:men/presentation/states/distribution_shares_state.dart';


class DisplayScreen extends  StatelessWidget {
  const DisplayScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DistributionSharesCubit, DistributionSharesState>(
      builder: (context, state) {
        return DisplayLayout(
            dataHeirs: state.heirsData,
        );
      },
    );
  }
}