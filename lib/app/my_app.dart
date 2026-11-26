import '../di/service _locator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/cubits/management_items_cubit.dart';
import '../presentation/cubits/distribution_shares_cubit.dart';
import 'package:men/presentation/screens/selection_screen.dart';


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
          BlocProvider<ManagementItemsCubit>(
              create: (context) =>
                  sl<ManagementItemsCubit>()
          ),
          BlocProvider<DistributionSharesCubit>(
              create: (context) =>
                  sl<DistributionSharesCubit>()
          )
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: SelectionScreen(),
        )
    );
  }
}