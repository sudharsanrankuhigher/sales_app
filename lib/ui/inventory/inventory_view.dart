import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../core/helper_functions/currency_helper.dart';
import '../widgets/app_card.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/primary_button.dart';
import 'inventory_viewmodel.dart';

class InventoryView extends StatelessWidget {
  const InventoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<InventoryViewModel>.reactive(
      viewModelBuilder: InventoryViewModel.new,
      builder: (context, viewModel, child) {
        final isWide = MediaQuery.of(context).size.width > 1100;
        return AppSidebarShell(
          title: 'Inventory',
          child: viewModel.isBusy && viewModel.items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          _SummaryCard(
                              title: 'Products',
                              value: viewModel.totalProducts.toString()),
                          _SummaryCard(
                              title: 'Units',
                              value: viewModel.totalUnits.toString()),
                          _SummaryCard(
                              title: 'Low Stock',
                              value: viewModel.lowStockItems.toString()),
                          _SummaryCard(
                              title: 'Inventory Value',
                              value: formatCurrency(viewModel.inventoryValue)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: viewModel.searchController,
                              decoration: InputDecoration(
                                hintText:
                                    'Search inventory by product or barcode',
                                prefixIcon: const Icon(Icons.search),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16)),
                              ),
                              onSubmitted: (_) => viewModel.loadInventory(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilterChip(
                            label: const Text('Low stock only'),
                            selected: viewModel.lowStockOnly,
                            onSelected: viewModel.toggleLowStock,
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 120,
                            child: PrimaryButton(
                              label: 'Search',
                              onPressed: viewModel.loadInventory,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: isWide
                            ? Row(
                                children: [
                                  Expanded(
                                      flex: 2,
                                      child:
                                          _InventoryList(viewModel: viewModel)),
                                  const SizedBox(width: 16),
                                  Expanded(
                                      child: _StockPanel(viewModel: viewModel)),
                                ],
                              )
                            : ListView(
                                children: [
                                  SizedBox(
                                      height: 360,
                                      child:
                                          _InventoryList(viewModel: viewModel)),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                      height: 420,
                                      child: _StockPanel(viewModel: viewModel)),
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

class _InventoryList extends StatelessWidget {
  const _InventoryList({required this.viewModel});

  final InventoryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: viewModel.items.isEmpty
          ? const Center(child: Text('No inventory items found.'))
          : ListView.separated(
              itemCount: viewModel.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final item = viewModel.items[index];
                final isSelected = item.id == viewModel.selectedProduct?.id;
                return ListTile(
                  selected: isSelected,
                  contentPadding: EdgeInsets.zero,
                  onTap: () => viewModel.selectProduct(item),
                  title: Text(item.name),
                  subtitle: Text(
                      '${item.category?.name ?? 'No category'} | Barcode: ${item.barcode.isEmpty ? 'N/A' : item.barcode}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Stock: ${item.stock}'),
                      Text(formatCurrency(item.costPrice)),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _StockPanel extends StatelessWidget {
  const _StockPanel({required this.viewModel});

  final InventoryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final product = viewModel.selectedProduct;
    return AppCard(
      child: product == null
          ? const Center(child: Text('Select a product to manage stock.'))
          : ListView(
              children: [
                Text(product.name,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('Current stock: ${product.stock}'),
                Text('Selling price: ${formatCurrency(product.price)}'),
                Text('Cost price: ${formatCurrency(product.costPrice)}'),
                const SizedBox(height: 16),
                TextField(
                  controller: viewModel.quantityController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Adjustment quantity'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: viewModel.stockController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Set exact stock'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: viewModel.noteController,
                  decoration: const InputDecoration(labelText: 'Note'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: viewModel.isAdjustingStock
                            ? null
                            : viewModel.removeStock,
                        child: const Text('Remove Stock'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: viewModel.isAdjustingStock
                            ? null
                            : viewModel.addStock,
                        child: const Text('Add Stock'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Set Stock',
                  isBusy: viewModel.isAdjustingStock,
                  onPressed: viewModel.setStock,
                ),
                if (viewModel.statusMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(viewModel.statusMessage!),
                ],
              ],
            ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value});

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
