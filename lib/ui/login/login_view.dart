import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../auth/auth_layout.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import 'login_viewmodel.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<LoginViewModel>.reactive(
      viewModelBuilder: LoginViewModel.new,
      builder: (context, viewModel, child) {
        return AuthLayout(
          title: 'Welcome back',
          subtitle:
              'Sign in to manage sales, invoices, customers, and GST billing.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                  controller: viewModel.emailController, label: 'Email'),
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
                label: 'Login',
                isBusy: viewModel.isBusy,
                onPressed: viewModel.login,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: viewModel.goToRegister,
                child: const Text('Create account'),
              ),
            ],
          ),
        );
      },
    );
  }
}
