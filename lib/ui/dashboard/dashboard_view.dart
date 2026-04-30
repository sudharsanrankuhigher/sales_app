import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../core/helper_functions/currency_helper.dart';
import '../widgets/app_card.dart';
import '../widgets/app_sidebar_shell.dart';
import 'dashboard_viewmodel.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<DashboardViewModel>.reactive(
      viewModelBuilder: DashboardViewModel.new,
      builder: (context, viewModel, child) {
        final dashboard = viewModel.dashboard;
        return AppSidebarShell(
          title: 'Dashboard',
          child: viewModel.isBusy
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: dashboard == null
                      ? Center(
                          child: Text(
                              viewModel.errorMessage ?? 'No dashboard data'))
                      : GridView.count(
                          crossAxisCount:
                              MediaQuery.of(context).size.width > 900 ? 4 : 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          children: [
                            _MetricCard(
                                title: 'Daily Sales',
                                value: formatCurrency(dashboard.dailySales)),
                            _MetricCard(
                                title: 'Weekly Sales',
                                value: formatCurrency(dashboard.weeklySales)),
                            _MetricCard(
                                title: 'Monthly Sales',
                                value: formatCurrency(dashboard.monthlySales)),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Revenue Trend'),
                                  const SizedBox(height: 16),
                                  ...dashboard.revenueSummary.map(
                                    (point) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                              width: 40,
                                              child: Text(point.label)),
                                          Expanded(
                                            child: LinearProgressIndicator(
                                              value: point.value == 0
                                                  ? 0
                                                  : point.value /
                                                      dashboard.monthlySales
                                                          .clamp(1,
                                                              double.infinity),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title),
          const SizedBox(height: 12),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }
}
