import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../core/helper_functions/currency_helper.dart';
import '../../core/model/product_model.dart';
import '../widgets/app_card.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/primary_button.dart';
import 'pos_viewmodel.dart';

class PosView extends StatelessWidget {
  const PosView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PosViewModel>.reactive(
      viewModelBuilder: PosViewModel.new,
      builder: (context, viewModel, child) {
        final isTablet = MediaQuery.of(context).size.width > 900;
        return AppSidebarShell(
          title: 'Point of Sale',
          child: viewModel.isBusy && viewModel.products.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: isTablet
                      ? Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: _ProductGrid(viewModel: viewModel),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 2,
                              child: _CartPanel(viewModel: viewModel),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(child: _ProductGrid(viewModel: viewModel)),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 480,
                              child: _CartPanel(viewModel: viewModel),
                            ),
                          ],
                        ),
                ),
        );
      },
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.viewModel});

  final PosViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: viewModel.searchController,
          onChanged: viewModel.updateSearch,
          decoration: InputDecoration(
            hintText: 'Search products by name, barcode, or category',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: viewModel.searchQuery.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      viewModel.searchController.clear();
                      viewModel.updateSearch('');
                    },
                    icon: const Icon(Icons.close),
                  ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final gridWidth = constraints.maxWidth;
              final crossAxisCount = gridWidth > 1200
                  ? 4
                  : gridWidth > 700
                      ? 2
                      : 1;
              final mainAxisExtent = crossAxisCount == 1 ? 200.0 : 220.0;

              return GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: mainAxisExtent,
                ),
                itemCount: viewModel.filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = viewModel.filteredProducts[index];
                  return _ProductCard(product: product, viewModel: viewModel);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.viewModel});

  final ProductModel product;
  final PosViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final quantity = viewModel.getCartQuantity(product.id);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(formatCurrency(product.price)),
          const SizedBox(height: 4),
          Text('Stock: ${product.stock}'),
          if (product.category?.name.isNotEmpty == true) ...[
            const SizedBox(height: 4),
            Text(
              product.category!.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (product.stock <= 5) ...[
            const SizedBox(height: 8),
            const Text('Low stock', style: TextStyle(color: Colors.red)),
          ],
          const Spacer(),
          Row(
            children: [
              _QuantityButton(
                icon: Icons.remove,
                onPressed: quantity > 0
                    ? () => viewModel.removeFromCart(product)
                    : null,
              ),
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    quantity.toString(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              _QuantityButton(
                icon: Icons.add,
                onPressed: product.stock > quantity
                    ? () => viewModel.addToCart(product)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(36, 36),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}

class _CartPanel extends StatelessWidget {
  const _CartPanel({required this.viewModel});

  final PosViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            initialValue: viewModel.selectedCustomer?.id,
            decoration: const InputDecoration(labelText: 'Customer'),
            items: viewModel.customers
                .map(
                  (customer) => DropdownMenuItem(
                    value: customer.id,
                    child: Text(
                      '${customer.name} | Balance: ${formatCurrency(customer.currentBalance)}',
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) {
                viewModel.updateCustomer(null);
                return;
              }
              final customer =
                  viewModel.customers.firstWhere((item) => item.id == value);
              viewModel.updateCustomer(customer);
            },
          ),
          if (viewModel.selectedCustomer != null) ...[
            const SizedBox(height: 8),
            Text(
              'Available balance: ${formatCurrency(viewModel.selectedCustomer!.currentBalance)}',
            ),
            TextFormField(
              initialValue: viewModel.previousBalanceUsed.toString(),
              decoration:
                  const InputDecoration(labelText: 'Use customer balance'),
              keyboardType: TextInputType.number,
              onChanged: (value) =>
                  viewModel.previousBalanceUsed = double.tryParse(value) ?? 0,
            ),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: viewModel.cartItems.length,
              itemBuilder: (context, index) {
                final item = viewModel.cartItems[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.product.name),
                  subtitle: Text(
                    '${item.quantity} x ${formatCurrency(item.product.price)}',
                  ),
                  trailing: SizedBox(
                    width: 116,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () =>
                              viewModel.removeFromCart(item.product),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(item.quantity.toString()),
                        IconButton(
                          onPressed: item.quantity < item.product.stock
                              ? () => viewModel.addToCart(item.product)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          TextFormField(
            initialValue: viewModel.invoiceDiscount.toString(),
            decoration: const InputDecoration(labelText: 'Invoice discount'),
            keyboardType: TextInputType.number,
            onChanged: (value) =>
                viewModel.invoiceDiscount = double.tryParse(value) ?? 0,
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: viewModel.taxPercent.toString(),
            decoration: const InputDecoration(labelText: 'GST %'),
            keyboardType: TextInputType.number,
            onChanged: (value) =>
                viewModel.taxPercent = double.tryParse(value) ?? 0,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: viewModel.paymentMethod,
            decoration: const InputDecoration(labelText: 'Payment method'),
            items: const ['Cash', 'Card', 'UPI']
                .map((method) =>
                    DropdownMenuItem(value: method, child: Text(method)))
                .toList(),
            onChanged: (value) => viewModel.paymentMethod = value ?? 'Cash',
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: viewModel.paidAmount.toString(),
            decoration: const InputDecoration(labelText: 'Collected amount'),
            keyboardType: TextInputType.number,
            onChanged: (value) =>
                viewModel.paidAmount = double.tryParse(value) ?? 0,
          ),
          const SizedBox(height: 12),
          Text('Subtotal: ${formatCurrency(viewModel.subTotal)}'),
          Text('GST: ${formatCurrency(viewModel.taxAmount)}'),
          Text('Grand Total: ${formatCurrency(viewModel.grandTotal)}'),
          Text(
              'Due stored to customer: ${formatCurrency(viewModel.dueAmount)}'),
          if (viewModel.statusMessage != null) ...[
            const SizedBox(height: 12),
            Text(viewModel.statusMessage!),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Generate Invoice',
            isBusy: viewModel.isBusy,
            onPressed: viewModel.checkout,
          ),
        ],
      ),
    );
  }
}
