import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../widgets/app_card.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import 'users_viewmodel.dart';

class UsersView extends StatelessWidget {
  const UsersView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<UsersViewModel>.reactive(
      viewModelBuilder: UsersViewModel.new,
      builder: (context, viewModel, child) {
        return AppSidebarShell(
          title: 'Users & Roles',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: !viewModel.canManageUsers
                ? Center(
                    child: Text(viewModel.statusMessage ?? 'Access denied.'))
                : MediaQuery.of(context).size.width > 1000
                    ? Row(
                        children: [
                          SizedBox(
                              width: 360,
                              child: _UserForm(viewModel: viewModel)),
                          const SizedBox(width: 16),
                          Expanded(child: _UserList(viewModel: viewModel)),
                        ],
                      )
                    : ListView(
                        children: [
                          _UserForm(viewModel: viewModel),
                          const SizedBox(height: 16),
                          SizedBox(
                              height: 460,
                              child: _UserList(viewModel: viewModel)),
                        ],
                      ),
          ),
        );
      },
    );
  }
}

class _UserForm extends StatelessWidget {
  const _UserForm({required this.viewModel});

  final UsersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(viewModel.isEditing ? 'Edit User' : 'Create User',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            AppTextField(controller: viewModel.nameController, label: 'Name'),
            const SizedBox(height: 12),
            AppTextField(controller: viewModel.emailController, label: 'Email'),
            const SizedBox(height: 12),
            AppTextField(controller: viewModel.phoneController, label: 'Phone'),
            const SizedBox(height: 12),
            AppTextField(
                controller: viewModel.passwordController, label: 'Password'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: viewModel.selectedRole,
              decoration: const InputDecoration(
                  labelText: 'Role', border: OutlineInputBorder()),
              items: const ['Admin', 'Manager', 'Cashier']
                  .map((role) =>
                      DropdownMenuItem(value: role, child: Text(role)))
                  .toList(),
              onChanged: (value) {
                viewModel.selectedRole = value ?? 'Cashier';
                viewModel.notifyListeners();
              },
            ),
            const SizedBox(height: 12),
            AppTextField(
                controller: viewModel.gstNumberController, label: 'GST Number'),
            const SizedBox(height: 12),
            SwitchListTile(
              value: viewModel.isActive,
              contentPadding: EdgeInsets.zero,
              title: const Text('Active user'),
              onChanged: (value) {
                viewModel.isActive = value;
                viewModel.notifyListeners();
              },
            ),
            PrimaryButton(
              label: viewModel.isEditing ? 'Update User' : 'Save User',
              isBusy: viewModel.isBusy,
              onPressed: viewModel.saveUser,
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

class _UserList extends StatelessWidget {
  const _UserList({required this.viewModel});

  final UsersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isBusy && viewModel.users.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return AppCard(
      child: viewModel.users.isEmpty
          ? const Center(child: Text('No users found.'))
          : ListView.separated(
              itemCount: viewModel.users.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final user = viewModel.users[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(user.name),
                  subtitle: Text('${user.role} | ${user.email}'),
                  trailing: SizedBox(
                    width: 160,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(user.isActive ? 'Active' : 'Inactive'),
                        IconButton(
                            onPressed: () => viewModel.startEditing(user),
                            icon: const Icon(Icons.edit_outlined)),
                        IconButton(
                          onPressed: viewModel.isDeleting
                              ? null
                              : () => viewModel.deleteUser(user.id),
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
