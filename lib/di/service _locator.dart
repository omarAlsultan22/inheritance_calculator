import 'domains/di_app.dart';
import 'package:get_it/get_it.dart';


final sl = GetIt.instance;

void setupServiceLocator() {
  // ============ Domains ============
  AppDependencies.register();
}