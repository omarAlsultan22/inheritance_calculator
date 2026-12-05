import '../../data/models/item_model.dart';
import '../states/management_items_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/use_cases/items_operators.dart';
import '../../domain/use_cases/update_heir_count.dart';


class ManagementItemsCubit extends Cubit<ManagementItemsState> {
  final UpdateHeirCount _updateItem;
  final ItemsOperators _itemsOperators;

  ManagementItemsCubit({
    required UpdateHeirCount updateItem,
    required ItemsOperators itemsOperators,
  })
      :
        _updateItem = updateItem,
        _itemsOperators = itemsOperators,
        super(ManagementItemsState());


  static ManagementItemsCubit get(context) => BlocProvider.of(context);

  void addHeir(String key) {
    final newState = _itemsOperators.addItem(key)!;
    emit(state.copyWith(
        isActive: newState.isActive,
        selectedItem: newState.selectedItem,
        selectedItems: [...state.selectedItems, ...newState.selectedItems])
    );
  }

  void updateHeir(HeirModel item) {
    _updateItem.updateItem(item);
    emit(state.copyWith());
  }

  void removeHeir(HeirModel item) {
    final newState = _itemsOperators.removeItem(item);
    emit(state.copyWith(
        isActive: newState.isActive,
        selectedItems: [...state.selectedItems, ...newState.selectedItems]));
  }
}
