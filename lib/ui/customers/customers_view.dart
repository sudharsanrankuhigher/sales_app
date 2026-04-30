import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../core/helper_functions/currency_helper.dart';
import '../widgets/app_card.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import 'customers_viewmodel.dart';

class CustomersView extends StatelessWidget {
  const CustomersView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CustomersViewModel>.reactive(
      viewModelBuilder: CustomersViewModel.new,
      builder: (context, viewModel, child) {
        final isWide = MediaQuery.of(context).size.width > 1100;
        return AppSidebarShell(
          title: 'Customers',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          width: 340,
                          child: _CustomerForm(viewModel: viewModel)),
                      const SizedBox(width: 16),
                      Expanded(
                          flex: 2, child: _CustomerList(viewModel: viewModel)),
                      const SizedBox(width: 16),
                      Expanded(child: _CustomerInvoices(viewModel: viewModel)),
                    ],
                  )
                : ListView(
                    children: [
                      _CustomerForm(viewModel: viewModel),
                      const SizedBox(height: 16),
                      SizedBox(
                          height: 420,
                          child: _CustomerList(viewModel: viewModel)),
                      const SizedBox(height: 16),
                      SizedBox(
                          height: 320,
                          child: _CustomerInvoices(viewModel: viewModel)),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _CustomerForm extends StatelessWidget {
  const _CustomerForm({required this.viewModel});

  final CustomersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              viewModel.isEditing ? 'Edit Customer' : 'Create Customer',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: viewModel.nameController, label: 'Customer name'),
            const SizedBox(height: 12),
            AppTextField(controller: viewModel.phoneController, label: 'Phone'),
            const SizedBox(height: 12),
            AppTextField(controller: viewModel.emailController, label: 'Email'),
            const SizedBox(height: 12),
            AppTextField(
                controller: viewModel.addressController, label: 'Address'),
            const SizedBox(height: 12),
            AppTextField(
                controller: viewModel.gstNumberController, label: 'GST Number'),
            const SizedBox(height: 12),
            AppTextField(
              controller: viewModel.openingBalanceController,
              label: 'Opening balance',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: viewModel.isEditing ? 'Update Customer' : 'Save Customer',
              isBusy: viewModel.isBusy,
              onPressed: viewModel.saveCustomer,
            ),
            if (viewModel.isEditing) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                  onPressed: viewModel.resetForm,
                  child: const Text('Cancel Editing')),
            ],
            if (viewModel.statusMessage != null) ...[
              const SizedBox(height: 12),
              Text(viewModel.statusMessage!),
            ],
          ],
        ),
      ),
    );
  }
}

class _CustomerList extends StatelessWidget {
  const _CustomerList({required this.viewModel});

  final CustomersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isBusy && viewModel.customers.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return AppCard(
      child: viewModel.customers.isEmpty
          ? const Center(child: Text('No customers found.'))
          : ListView.separated(
              itemCount: viewModel.customers.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final customer = viewModel.customers[index];
                final isSelected = customer.id == viewModel.selectedCustomerId;
                return ListTile(
                  selected: isSelected,
                  contentPadding: EdgeInsets.zero,
                  onTap: () => viewModel.loadCustomerInvoices(customer.id),
                  title: Text(customer.name),
                  subtitle: Text('${customer.phone} | ${customer.email}'),
                  trailing: SizedBox(
                    width: 150,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            formatCurrency(customer.currentBalance),
                            textAlign: TextAlign.end,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        IconButton(
                          onPressed: () => viewModel.startEditing(customer),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          onPressed: viewModel.isDeleting
                              ? null
                              : () => viewModel.deleteCustomer(customer.id),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _CustomerInvoices extends StatelessWidget {
  const _CustomerInvoices({required this.viewModel});

  final CustomersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: viewModel.selectedCustomerId == null
          ? const Center(child: Text('Select a customer to view invoices.'))
          : viewModel.isLoadingInvoices
              ? const Center(child: CircularProgressIndicator())
              : viewModel.selectedCustomerInvoices.isEmpty
                  ? const Center(
                      child: Text('No invoices found for this customer.'))
                  : ListView.separated(
                      itemCount: viewModel.selectedCustomerInvoices.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        final invoice =
                            viewModel.selectedCustomerInvoices[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(invoice.invoiceNumber),
                          subtitle: Text(invoice.paymentMethod),
                          trailing: Text(formatCurrency(invoice.grandTotal)),
                        );
                      },
                    ),
    );
  }
}
