import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../core/helper_functions/currency_helper.dart';
import '../widgets/app_card.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import 'product_viewmodel.dart';

class ProductView extends StatelessWidget {
  const ProductView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ProductViewModel>.reactive(
      viewModelBuilder: ProductViewModel.new,
      builder: (context, viewModel, child) {
        final isWide = MediaQuery.of(context).size.width > 1000;
        return AppSidebarShell(
          title: 'Products',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          width: 380,
                          child: _ProductForm(viewModel: viewModel)),
                      const SizedBox(width: 16),
                      Expanded(child: _ProductList(viewModel: viewModel)),
                    ],
                  )
                : Column(
                    children: [
                      _ProductForm(viewModel: viewModel),
                      const SizedBox(height: 16),
                      Expanded(child: _ProductList(viewModel: viewModel)),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _ProductForm extends StatelessWidget {
  const _ProductForm({required this.viewModel});

  final ProductViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              viewModel.isEditing ? 'Edit Product' : 'Create Product',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: viewModel.nameController, label: 'Product name'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: viewModel.selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String>(
                    value: null, child: Text('No category')),
                ...viewModel.categories.map(
                  (category) => DropdownMenuItem<String>(
                    value: category.id,
                    child: Text(category.name),
                  ),
                ),
              ],
              onChanged: (value) {
                viewModel.selectedCategoryId = value;
                viewModel.notifyListeners();
              },
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: viewModel.priceController,
              label: 'Price',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: viewModel.stockController,
              label: 'Stock',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            AppTextField(
                controller: viewModel.barcodeController, label: 'Barcode'),
            const SizedBox(height: 12),
            AppTextField(
                controller: viewModel.imageController, label: 'Image URL'),
            const SizedBox(height: 12),
            AppTextField(
              controller: viewModel.taxPercentController,
              label: 'Tax %',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: viewModel.isEditing ? 'Update Product' : 'Save Product',
              isBusy: viewModel.isBusy,
              onPressed: viewModel.saveProduct,
            ),
            if (viewModel.isEditing) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: viewModel.resetForm,
                child: const Text('Cancel Editing'),
              ),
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

class _ProductList extends StatelessWidget {
  const _ProductList({required this.viewModel});

  final ProductViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isBusy && viewModel.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return AppCard(
      child: viewModel.products.isEmpty
          ? const Center(child: Text('No products found.'))
          : ListView.separated(
              itemCount: viewModel.products.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final product = viewModel.products[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(product.name),
                  subtitle: Text(
                    [
                      if (product.category?.name.isNotEmpty == true)
                        product.category!.name,
                      'Stock: ${product.stock}',
                      'Tax: ${product.taxPercent.toStringAsFixed(2)}%',
                    ].join(' | '),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE2E8F0),
                    child: Text(product.name.isEmpty
                        ? '?'
                        : product.name[0].toUpperCase()),
                  ),
                  trailing: SizedBox(
                    width: 180,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          formatCurrency(product.price),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        IconButton(
                          onPressed: () => viewModel.startEditing(product),
                          icon: const Icon(Icons.edit_outlined),
                          tooltip: 'Edit',
                        ),
                        IconButton(
                          onPressed: viewModel.isDeleting
                              ? null
                              : () => viewModel.deleteProduct(product.id),
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Delete',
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
