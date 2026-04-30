import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../core/helper_functions/currency_helper.dart';
import '../widgets/app_card.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/primary_button.dart';
import 'reports_viewmodel.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ReportsViewModel>.reactive(
      viewModelBuilder: ReportsViewModel.new,
      builder: (context, viewModel, child) {
        final report = viewModel.report;
        return AppSidebarShell(
          title: 'Reports',
          child: viewModel.isBusy && report == null
              ? const Center(child: CircularProgressIndicator())
              : report == null
                  ? Center(
                      child: Text(
                        viewModel.statusMessage ?? 'No report data available.',
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Date-wise Sales Report',
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _pickDate(context, viewModel, true),
                                icon: const Icon(Icons.date_range_outlined),
                                label: Text(viewModel.dateFrom ?? 'From date'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _pickDate(context, viewModel, false),
                                icon: const Icon(Icons.event_outlined),
                                label: Text(viewModel.dateTo ?? 'To date'),
                              ),
                              SizedBox(
                                width: 110,
                                child: PrimaryButton(
                                  label: 'Apply',
                                  isBusy: viewModel.isBusy,
                                  onPressed: viewModel.loadReports,
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  viewModel.clearFilters();
                                  viewModel.loadReports();
                                },
                                child: const Text('Clear'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Range: ${viewModel.dateRangeLabel}'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: 140,
                                child: PrimaryButton(
                                  label: 'Export PDF',
                                  isBusy: viewModel.isExportingPdf,
                                  onPressed: viewModel.exportPdf,
                                ),
                              ),
                              SizedBox(
                                width: 140,
                                child: PrimaryButton(
                                  label: 'Export XLSX',
                                  isBusy: viewModel.isExportingXlsx,
                                  onPressed: viewModel.exportXlsx,
                                ),
                              ),
                              SizedBox(
                                width: 140,
                                child: PrimaryButton(
                                  label: 'Export CSV',
                                  isBusy: viewModel.isExportingCsv,
                                  onPressed: viewModel.exportCsv,
                                ),
                              ),
                            ],
                          ),
                          if (viewModel.statusMessage != null) ...[
                            const SizedBox(height: 12),
                            Text(viewModel.statusMessage!),
                          ],
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            children: [
                              _MetricCard(
                                title: 'Total Sales',
                                value: formatCurrency(
                                    report.salesReport.totalSales),
                              ),
                              _MetricCard(
                                title: 'Invoices',
                                value:
                                    report.salesReport.invoiceCount.toString(),
                              ),
                              _MetricCard(
                                title: 'Total Due',
                                value:
                                    formatCurrency(report.salesReport.totalDue),
                              ),
                              _MetricCard(
                                title: 'Estimated Profit',
                                value: formatCurrency(
                                    report.profitLoss.estimatedProfit),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Date-wise Sales with Product and Amount',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 420,
                                  child: report.dateWiseSales.isEmpty
                                      ? const Center(
                                          child: Text(
                                            'No date-wise sales found for the selected range.',
                                          ),
                                        )
                                      : ListView.separated(
                                          itemCount:
                                              report.dateWiseSales.length,
                                          separatorBuilder: (_, __) =>
                                              const Divider(),
                                          itemBuilder: (context, index) {
                                            final item =
                                                report.dateWiseSales[index];
                                            return ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              title: Text(item.productName),
                                              subtitle: Text(
                                                '${item.date} | ${item.invoiceNumber} | ${item.customerName} | Qty: ${item.quantity}',
                                              ),
                                              trailing: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  Text(formatCurrency(
                                                      item.salesAmount)),
                                                  Text(
                                                    '@ ${formatCurrency(item.unitPrice)}',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall,
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Payment Breakdown',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 12),
                                ...report.salesReport.paymentBreakdown.map(
                                  (item) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(item.label),
                                    subtitle: Text('${item.count} invoices'),
                                    trailing: Text(formatCurrency(item.value)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Top Product Performance',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 12),
                                ...report.productPerformance.take(8).map(
                                      (item) => ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(item.name),
                                        subtitle:
                                            Text('Sold: ${item.soldQuantity}'),
                                        trailing:
                                            Text(formatCurrency(item.revenue)),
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

  Future<void> _pickDate(
    BuildContext context,
    ReportsViewModel viewModel,
    bool isFrom,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) {
      return;
    }
    if (isFrom) {
      viewModel.setDateFrom(picked);
    } else {
      viewModel.setDateTo(picked);
    }
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
