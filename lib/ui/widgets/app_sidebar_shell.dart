import 'package:flutter/material.dart';

import '../../app/app.router.dart';
import '../../core/constants/app_colors.dart';

class AppSidebarShell extends StatelessWidget {
  const AppSidebarShell({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  static const double _desktopBreakpoint = 1024;
  static const double _sidebarWidth = 280;

  @override
  Widget build(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name ?? '';
    final isDesktop = MediaQuery.of(context).size.width >= _desktopBreakpoint;
    final sidebar = _SidebarNavigation(currentRoute: currentRoute);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      drawer: isDesktop ? null : Drawer(child: sidebar),
      body: Row(
        children: [
          if (isDesktop)
            Container(
              width: _sidebarWidth,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: sidebar,
            ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _SidebarNavigation extends StatelessWidget {
  const _SidebarNavigation({required this.currentRoute});

  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.storefront_rounded,
                        color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sales Manager',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Business control center',
                          style: TextStyle(color: Color(0xFFCCFBF1)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Navigation',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  for (final item in _navItems)
                    _SidebarTile(
                      item: item,
                      isSelected: currentRoute == item.route,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.isSelected,
  });

  final _SidebarItem item;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isSelected ? const Color(0xFFCCFBF1) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (ModalRoute.of(context)?.settings.name == item.route) {
              Navigator.of(context).maybePop();
              return;
            }

            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
            }
            navigator.pushReplacementNamed(item.route);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  color:
                      isSelected ? AppColors.primary : const Color(0xFF475569),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFF0F172A),
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarItem {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;
}

const List<_SidebarItem> _navItems = [
  _SidebarItem(
    label: 'Dashboard',
    icon: Icons.dashboard_rounded,
    route: Routes.dashboardView,
  ),
  _SidebarItem(
    label: 'POS',
    icon: Icons.point_of_sale_rounded,
    route: Routes.posView,
  ),
  _SidebarItem(
    label: 'Inventory',
    icon: Icons.inventory_2_rounded,
    route: Routes.inventoryView,
  ),
  _SidebarItem(
    label: 'Categories',
    icon: Icons.category_rounded,
    route: Routes.categoryView,
  ),
  _SidebarItem(
    label: 'Product',
    icon: Icons.shopping_bag_rounded,
    route: Routes.productView,
  ),
  _SidebarItem(
    label: 'Invoices',
    icon: Icons.receipt_long_rounded,
    route: Routes.invoiceView,
  ),
  _SidebarItem(
    label: 'Customers',
    icon: Icons.groups_rounded,
    route: Routes.customersView,
  ),
  _SidebarItem(
    label: 'Reports',
    icon: Icons.bar_chart_rounded,
    route: Routes.reportsView,
  ),
  _SidebarItem(
    label: 'Users',
    icon: Icons.manage_accounts_rounded,
    route: Routes.usersView,
  ),
];
