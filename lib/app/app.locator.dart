import 'package:get_it/get_it.dart';
import 'package:stacked_services/stacked_services.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/category_service.dart';
import '../services/customer_service.dart';
import '../services/dashboard_service.dart';
import '../services/download_service.dart';
import '../services/invoice_service.dart';
import '../services/pos_service.dart';
import '../services/product_service.dart';
import '../services/report_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';

final locator = GetIt.instance;

void setupLocator() {
  locator.registerLazySingleton(() => NavigationService());
  locator.registerLazySingleton(SessionService.new);
  locator.registerLazySingleton(ApiService.new);
  locator.registerLazySingleton(
    () => AuthService(locator<ApiService>(), locator<SessionService>()),
  );
  locator.registerLazySingleton(() => CategoryService(locator<ApiService>()));
  locator.registerLazySingleton(() => CustomerService(locator<ApiService>()));
  locator.registerLazySingleton(() => DashboardService(locator<ApiService>()));
  locator.registerLazySingleton(DownloadService.new);
  locator.registerLazySingleton(() => InvoiceService(locator<ApiService>()));
  locator.registerLazySingleton(() => PosService(locator<ApiService>()));
  locator.registerLazySingleton(() => ProductService(locator<ApiService>()));
  locator.registerLazySingleton(() => ReportService(locator<ApiService>()));
  locator.registerLazySingleton(() => UserService(locator<ApiService>()));
}
