import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../app/app.locator.dart';
import '../../core/model/customer_model.dart';
import '../../core/model/invoice_model.dart';
import '../../services/customer_service.dart';

class CustomersViewModel extends BaseViewModel {
  CustomersViewModel() {
    loadCustomers();
  }

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final gstNumberController = TextEditingController();
  final openingBalanceController = TextEditingController(text: '0');

  final _customerService = locator<CustomerService>();
  List<CustomerModel> customers = [];
  List<InvoiceModel> selectedCustomerInvoices = [];
  String? selectedCustomerId;
  String? editingCustomerId;
  String? statusMessage;
  bool isDeleting = false;
  bool isLoadingInvoices = false;

  bool get isEditing => editingCustomerId != null;

  Future<void> loadCustomers() async {
    setBusy(true);
    notifyListeners();
    try {
      customers = await _customerService.fetchCustomers();
      if (selectedCustomerId != null) {
        await loadCustomerInvoices(selectedCustomerId!);
      }
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  Future<void> loadCustomerInvoices(String customerId) async {
    isLoadingInvoices = true;
    selectedCustomerId = customerId;
    notifyListeners();
    try {
      selectedCustomerInvoices =
          await _customerService.fetchCustomerInvoices(customerId);
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      isLoadingInvoices = false;
      notifyListeners();
    }
  }

  void startEditing(CustomerModel customer) {
    editingCustomerId = customer.id;
    nameController.text = customer.name;
    phoneController.text = customer.phone;
    emailController.text = customer.email;
    addressController.text = customer.address;
    gstNumberController.text = customer.gstNumber;
    openingBalanceController.text = customer.openingBalance.toString();
    notifyListeners();
  }

  void resetForm() {
    editingCustomerId = null;
    nameController.clear();
    phoneController.clear();
    emailController.clear();
    addressController.clear();
    gstNumberController.clear();
    openingBalanceController.text = '0';
    statusMessage = null;
    notifyListeners();
  }

  Future<void> saveCustomer() async {
    setBusy(true);
    statusMessage = null;
    notifyListeners();

    try {
      if (isEditing) {
        await _customerService.updateCustomer(
          id: editingCustomerId!,
          name: nameController.text.trim(),
          phone: phoneController.text.trim(),
          email: emailController.text.trim(),
          address: addressController.text.trim(),
          gstNumber: gstNumberController.text.trim(),
          openingBalance:
              double.tryParse(openingBalanceController.text.trim()) ?? 0,
        );
        statusMessage = 'Customer updated successfully.';
      } else {
        await _customerService.createCustomer(
          name: nameController.text.trim(),
          phone: phoneController.text.trim(),
          email: emailController.text.trim(),
          address: addressController.text.trim(),
          gstNumber: gstNumberController.text.trim(),
          openingBalance:
              double.tryParse(openingBalanceController.text.trim()) ?? 0,
        );
        statusMessage = 'Customer created successfully.';
      }
      resetForm();
      await loadCustomers();
    } catch (error) {
      statusMessage = error.toString();
      setBusy(false);
      notifyListeners();
    }
  }

  Future<void> deleteCustomer(String id) async {
    isDeleting = true;
    statusMessage = null;
    notifyListeners();
    try {
      await _customerService.deleteCustomer(id);
      if (editingCustomerId == id) {
        resetForm();
      }
      if (selectedCustomerId == id) {
        selectedCustomerId = null;
        selectedCustomerInvoices = [];
      }
      statusMessage = 'Customer deleted successfully.';
      await loadCustomers();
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
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    gstNumberController.dispose();
    openingBalanceController.dispose();
    super.dispose();
  }
}
