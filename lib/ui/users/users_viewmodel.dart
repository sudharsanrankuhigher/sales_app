import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../app/app.locator.dart';
import '../../core/model/user_model.dart';
import '../../services/session_service.dart';
import '../../services/user_service.dart';

class UsersViewModel extends BaseViewModel {
  UsersViewModel() {
    loadUsers();
  }

  final _userService = locator<UserService>();
  final _sessionService = locator<SessionService>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final gstNumberController = TextEditingController();

  List<UserModel> users = [];
  String selectedRole = 'Cashier';
  bool isActive = true;
  String? editingUserId;
  String? statusMessage;
  bool isDeleting = false;

  bool get isEditing => editingUserId != null;
  bool get canManageUsers => _sessionService.currentUser?.role == 'Admin';

  Future<void> loadUsers() async {
    if (!canManageUsers) {
      statusMessage = 'Only Admin users can manage users.';
      notifyListeners();
      return;
    }

    setBusy(true);
    notifyListeners();
    try {
      users = await _userService.fetchUsers();
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void startEditing(UserModel user) {
    editingUserId = user.id;
    nameController.text = user.name;
    emailController.text = user.email;
    phoneController.text = user.phone;
    passwordController.clear();
    gstNumberController.text = user.gstNumber;
    selectedRole = user.role;
    isActive = user.isActive;
    notifyListeners();
  }

  void resetForm() {
    editingUserId = null;
    nameController.clear();
    emailController.clear();
    phoneController.clear();
    passwordController.clear();
    gstNumberController.clear();
    selectedRole = 'Cashier';
    isActive = true;
    statusMessage = null;
    notifyListeners();
  }

  Future<void> saveUser() async {
    if (!canManageUsers) {
      statusMessage = 'Only Admin users can manage users.';
      notifyListeners();
      return;
    }

    setBusy(true);
    statusMessage = null;
    notifyListeners();

    try {
      if (isEditing) {
        await _userService.updateUser(
          id: editingUserId!,
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          phone: phoneController.text.trim(),
          role: selectedRole,
          gstNumber: gstNumberController.text.trim(),
          isActive: isActive,
          password: passwordController.text.trim(),
        );
        statusMessage = 'User updated successfully.';
      } else {
        await _userService.createUser(
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          phone: phoneController.text.trim(),
          password: passwordController.text.trim(),
          role: selectedRole,
          gstNumber: gstNumberController.text.trim(),
          isActive: isActive,
        );
        statusMessage = 'User created successfully.';
      }
      resetForm();
      await loadUsers();
    } catch (error) {
      statusMessage = error.toString();
      setBusy(false);
      notifyListeners();
    }
  }

  Future<void> deleteUser(String id) async {
    isDeleting = true;
    notifyListeners();
    try {
      await _userService.deleteUser(id);
      if (editingUserId == id) {
        resetForm();
      }
      statusMessage = 'User deleted successfully.';
      await loadUsers();
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      isDeleting = false;
      notifyListeners();
    }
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
