import '../layouts/selection_layout.dart';
import 'package:material_ui/material_ui.dart';
import '../states/management_items_state.dart';
import '../cubits/management_items_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class SelectionScreen extends StatelessWidget {
  const SelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ManagementItemsCubit, ManagementItemsState>(
      builder: (context, state) {
        final _dataCubit = ManagementItemsCubit.get(context);
        return SelectionLayout(
          isActive: state.isActive,
          selectedItem: state.selectedItem,
          addHeir: (key) => _dataCubit.addHeir(key!),
          updateHeir: (item) => _dataCubit.updateHeir(item),
          removeHeir: (item) => _dataCubit.removeHeir(item),
        );
      },
    );
  }
}