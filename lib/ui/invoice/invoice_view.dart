import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../core/helper_functions/currency_helper.dart';
import '../widgets/app_card.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/primary_button.dart';
import 'invoice_viewmodel.dart';

class InvoiceView extends StatelessWidget {
  const InvoiceView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<InvoiceViewModel>.reactive(
      viewModelBuilder: InvoiceViewModel.new,
      builder: (context, viewModel, child) {
        final isWide = MediaQuery.of(context).size.width > 1000;
        return AppSidebarShell(
          title: 'Invoices',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: viewModel.isBusy && viewModel.invoices.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : isWide
                    ? Row(
                        children: [
                          Expanded(child: _InvoiceList(viewModel: viewModel)),
                          const SizedBox(width: 16),
                          Expanded(child: _InvoiceDetail(viewModel: viewModel)),
                        ],
                      )
                    : ListView(
                        children: [
                          SizedBox(
                              height: 320,
                              child: _InvoiceList(viewModel: viewModel)),
                          const SizedBox(height: 16),
                          SizedBox(
                              height: 460,
                              child: _InvoiceDetail(viewModel: viewModel)),
                        ],
                      ),
          ),
        );
      },
    );
  }
}

class _InvoiceList extends StatelessWidget {
  const _InvoiceList({required this.viewModel});

  final InvoiceViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: viewModel.invoices.isEmpty
          ? const Center(child: Text('No invoices found.'))
          : ListView.separated(
              itemCount: viewModel.invoices.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final invoice = viewModel.invoices[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () => viewModel.loadInvoiceDetail(invoice.id),
                  title: Text(invoice.invoiceNumber),
                  subtitle: Text(
                      '${invoice.customerName} | ${invoice.paymentMethod}'),
                  trailing: Text(formatCurrency(invoice.grandTotal)),
                );
              },
            ),
    );
  }
}

class _InvoiceDetail extends StatelessWidget {
  const _InvoiceDetail({required this.viewModel});

  final InvoiceViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final invoice = viewModel.selectedInvoice;
    return AppCard(
      child: invoice == null
          ? const Center(child: Text('Select an invoice to view details.'))
          : viewModel.isLoadingDetail
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            invoice.invoiceNumber,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: PrimaryButton(
                            label: 'Download PDF',
                            isBusy: viewModel.isDownloadingPdf,
                            onPressed: viewModel.downloadSelectedInvoicePdf,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Customer: ${invoice.customerName}'),
                    Text('Payment: ${invoice.paymentMethod}'),
                    Text('GST: ${invoice.gstNumber}'),
                    const SizedBox(height: 8),
                    if (viewModel.statusMessage != null) ...[
                      Text(viewModel.statusMessage!),
                      const SizedBox(height: 8),
                    ],
                    Expanded(
                      child: ListView.separated(
                        itemCount: invoice.items.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final item = invoice.items[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.name),
                            subtitle: Text(
                                '${item.quantity} x ${formatCurrency(item.price)}'),
                            trailing: Text(
                                formatCurrency(item.quantity * item.price)),
                          );
                        },
                      ),
                    ),
                    const Divider(),
                    Text('Paid: ${formatCurrency(invoice.paidAmount)}'),
                    Text('Due: ${formatCurrency(invoice.dueAmount)}'),
                    Text('Grand Total: ${formatCurrency(invoice.grandTotal)}'),
                  ],
                ),
    );
  }
}
