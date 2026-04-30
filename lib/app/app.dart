import 'package:flutter/material.dart';
import 'package:stacked_services/stacked_services.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import 'app.locator.dart';
import 'app.router.dart';

class SalesManagementApp extends StatelessWidget {
  SalesManagementApp({super.key});

  final _router = StackedRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      navigatorKey: locator<NavigationService>().navigatorKey,
      onGenerateRoute: _router.onGenerateRoute,
      initialRoute: Routes.loginView,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.surface,
        appBarTheme: const AppBarTheme(centerTitle: false),
        useMaterial3: true,
      ),
    );
  }
}
//flutter pub get
//flutter build web
//dir build
//git rm -r --cached build/
//git add -f build/web
// git add .
// git commit -m "Deploy web build"
// git push -u origin web-deploy --force


