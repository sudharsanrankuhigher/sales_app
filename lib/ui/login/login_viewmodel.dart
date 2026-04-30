import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

import '../../app/app.locator.dart';
import '../../app/app.router.dart';
import '../../services/auth_service.dart';

class LoginViewModel extends BaseViewModel {
  final emailController = TextEditingController(text: 'admin@example.com');
  final passwordController = TextEditingController(text: 'password123');

  final _authService = locator<AuthService>();
  final _navigationService = locator<NavigationService>();

  String? errorMessage;

  Future<void> login() async {
    setBusy(true);
    errorMessage = null;
    notifyListeners();

    try {
      await _authService.login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      _navigationService.clearStackAndShow(Routes.dashboardView);
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void goToRegister() {
    _navigationService.navigateTo(Routes.registerView);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
