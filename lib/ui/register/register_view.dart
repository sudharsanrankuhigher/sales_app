import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../auth/auth_layout.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import 'register_viewmodel.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<RegisterViewModel>.reactive(
      viewModelBuilder: RegisterViewModel.new,
      builder: (context, viewModel, child) {
        return AuthLayout(
          title: 'Create account',
          subtitle:
              'GST number is required so every invoice can be generated with tax details.',
          child: Column(
            children: [
              AppTextField(
                  controller: viewModel.nameController, label: 'Full name'),
              const SizedBox(height: 16),
              AppTextField(
                  controller: viewModel.emailController, label: 'Email'),
              const SizedBox(height: 16),
              AppTextField(
                controller: viewModel.phoneController,
                label: 'Phone',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              AppTextField(
                  controller: viewModel.gstNumberController,
                  label: 'GST Number'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: viewModel.selectedRole,
                decoration: InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                items: const ['Admin', 'Manager', 'Cashier']
                    .map((role) =>
                        DropdownMenuItem(value: role, child: Text(role)))
                    .toList(),
                onChanged: viewModel.updateRole,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: viewModel.passwordController,
                label: 'Password',
                obscureText: true,
              ),
              if (viewModel.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(viewModel.errorMessage!,
                    style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Register',
                isBusy: viewModel.isBusy,
                onPressed: viewModel.register,
              ),
            ],
          ),
        );
      },
    );
  }
}
