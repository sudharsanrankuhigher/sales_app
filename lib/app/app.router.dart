import 'package:flutter/material.dart';

import '../core/navigation/app_routes.dart';
import '../ui/category/category_view.dart';
import '../ui/customers/customers_view.dart';
import '../ui/dashboard/dashboard_view.dart';
import '../ui/inventory/inventory_view.dart';
import '../ui/invoice/invoice_view.dart';
import '../ui/login/login_view.dart';
import '../ui/pos/pos_view.dart';
import '../ui/product/product_view.dart';
import '../ui/register/register_view.dart';
import '../ui/reports/reports_view.dart';
import '../ui/users/users_view.dart';

class Routes {
  static const loginView = AppRoutes.login;
  static const registerView = AppRoutes.register;
  static const dashboardView = AppRoutes.dashboard;
  static const posView = AppRoutes.pos;
  static const inventoryView = AppRoutes.inventory;
  static const categoryView = AppRoutes.categories;
  static const productView = AppRoutes.products;
  static const invoiceView = AppRoutes.invoices;
  static const customersView = AppRoutes.customers;
  static const reportsView = AppRoutes.reports;
  static const usersView = AppRoutes.users;
}

class StackedRouter {
  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.loginView:
        return _page(const LoginView(), settings);
      case Routes.registerView:
        return _page(const RegisterView(), settings);
      case Routes.dashboardView:
        return _page(const DashboardView(), settings);
      case Routes.posView:
        return _page(const PosView(), settings);
      case Routes.inventoryView:
        return _page(const InventoryView(), settings);
      case Routes.categoryView:
        return _page(const CategoryView(), settings);
      case Routes.productView:
        return _page(const ProductView(), settings);
      case Routes.invoiceView:
        return _page(const InvoiceView(), settings);
      case Routes.customersView:
        return _page(const CustomersView(), settings);
      case Routes.reportsView:
        return _page(const ReportsView(), settings);
      case Routes.usersView:
        return _page(const UsersView(), settings);
      default:
        return _page(const LoginView(), settings);
    }
  }

  MaterialPageRoute<dynamic> _page(Widget child, RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => child,
      settings: settings,
    );
  }
}
