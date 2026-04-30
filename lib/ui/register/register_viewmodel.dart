import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

import '../../app/app.locator.dart';
import '../../app/app.router.dart';
import '../../services/auth_service.dart';

class RegisterViewModel extends BaseViewModel {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final gstNumberController = TextEditingController();
  String selectedRole = 'Admin';
  String? errorMessage;

  final _authService = locator<AuthService>();
  final _navigationService = locator<NavigationService>();

  Future<void> register() async {
    setBusy(true);
    errorMessage = null;
    notifyListeners();

    try {
      await _authService.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        password: passwordController.text.trim(),
        gstNumber: gstNumberController.text.trim(),
        role: selectedRole,
      );
      _navigationService.clearStackAndShow(Routes.dashboardView);
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void updateRole(String? value) {
    selectedRole = value ?? 'Admin';
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    gstNumberController.dispose();
    super.dispose();
  }
}
