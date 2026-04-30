import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../widgets/app_card.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import 'category_viewmodel.dart';

class CategoryView extends StatelessWidget {
  const CategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CategoryViewModel>.reactive(
      viewModelBuilder: CategoryViewModel.new,
      builder: (context, viewModel, child) {
        final isWide = MediaQuery.of(context).size.width > 900;
        return AppSidebarShell(
          title: 'Categories',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: isWide
                ? Row(
                    children: [
                      SizedBox(
                          width: 360,
                          child: _CategoryForm(viewModel: viewModel)),
                      const SizedBox(width: 16),
                      Expanded(child: _CategoryList(viewModel: viewModel)),
                    ],
                  )
                : Column(
                    children: [
                      _CategoryForm(viewModel: viewModel),
                      const SizedBox(height: 16),
                      Expanded(child: _CategoryList(viewModel: viewModel)),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _CategoryForm extends StatelessWidget {
  const _CategoryForm({required this.viewModel});

  final CategoryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              viewModel.isEditing ? 'Edit Category' : 'Create Category',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: viewModel.nameController, label: 'Category name'),
            const SizedBox(height: 12),
            AppTextField(
                controller: viewModel.descriptionController,
                label: 'Description'),
            const SizedBox(height: 16),
            PrimaryButton(
              label: viewModel.isEditing ? 'Update Category' : 'Save Category',
              isBusy: viewModel.isBusy,
              onPressed: viewModel.saveCategory,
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

class _CategoryList extends StatelessWidget {
  const _CategoryList({required this.viewModel});

  final CategoryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isBusy && viewModel.categories.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return AppCard(
      child: viewModel.categories.isEmpty
          ? const Center(child: Text('No categories found.'))
          : ListView.separated(
              itemCount: viewModel.categories.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final category = viewModel.categories[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(category.name),
                  subtitle: Text(
                    category.description.isEmpty
                        ? 'No description added.'
                        : category.description,
                  ),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        onPressed: () => viewModel.startEditing(category),
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit',
                      ),
                      IconButton(
                        onPressed: viewModel.isDeleting
                            ? null
                            : () => viewModel.deleteCategory(category.id),
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete',
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
