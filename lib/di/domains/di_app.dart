import '../service _locator.dart';
import '../../domain/use_cases/rest_the_extra.dart';
import '../../domain/use_cases/items_operators.dart';
import '../../domain/use_cases/update_heir_count.dart';
import '../../domain/use_cases/share_distribution.dart';
import '../../presentation/cubits/management_items_cubit.dart';
import '../../presentation/cubits/distribution_shares_cubit.dart';


class AppDependencies {
  static void register() {
    // UseCase
    sl.registerLazySingleton(() =>
        UpdateHeirCount()
    );

    sl.registerLazySingleton(() =>
        RestTheExtra()
    );

    sl.registerLazySingleton(() =>
        ItemsOperators()
    );

    sl.registerLazySingleton(() =>
        ShareDistribution()
    );

    // Cubit
    sl.registerFactory(() =>
        ManagementItemsCubit(
            updateItem: sl<UpdateHeirCount>(),
            itemsOperators: sl<ItemsOperators>()
        )
    );
    sl.registerFactory(() =>
        DistributionSharesCubit(
            restTheExtra: sl<RestTheExtra>(),
            shareDistribution: sl<ShareDistribution>()
        )
    );
  }
}
