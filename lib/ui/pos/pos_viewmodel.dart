import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../app/app.locator.dart';
import '../../core/model/customer_model.dart';
import '../../core/model/invoice_model.dart';
import '../../core/model/product_model.dart';
import '../../services/pos_service.dart';

class CartItem {
  CartItem({
    required this.product,
    this.quantity = 1,
    this.discount = 0,
  });

  final ProductModel product;
  int quantity;
  double discount;
}

class PosViewModel extends BaseViewModel {
  PosViewModel() {
    loadData();
  }

  final _posService = locator<PosService>();
  final searchController = TextEditingController();
  final List<CartItem> cartItems = [];
  List<ProductModel> products = [];
  List<CustomerModel> customers = [];
  CustomerModel? selectedCustomer;
  double invoiceDiscount = 0;
  double taxPercent = 18;
  double paidAmount = 0;
  double previousBalanceUsed = 0;
  String paymentMethod = 'Cash';
  String searchQuery = '';
  String? statusMessage;

  List<ProductModel> get filteredProducts {
    if (searchQuery.trim().isEmpty) {
      return products;
    }

    final query = searchQuery.trim().toLowerCase();
    return products.where((product) {
      return product.name.toLowerCase().contains(query) ||
          product.barcode.toLowerCase().contains(query) ||
          (product.category?.name.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Future<void> loadData() async {
    setBusy(true);
    notifyListeners();
    try {
      products = await _posService.fetchProducts();
      customers = await _posService.fetchCustomers();
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void updateSearch(String value) {
    searchQuery = value;
    notifyListeners();
  }

  int getCartQuantity(String productId) {
    final index = cartItems.indexWhere((item) => item.product.id == productId);
    if (index < 0) {
      return 0;
    }
    return cartItems[index].quantity;
  }

  void addToCart(ProductModel product) {
    final index = cartItems.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      if (cartItems[index].quantity < product.stock) {
        cartItems[index].quantity += 1;
      }
    } else if (product.stock > 0) {
      cartItems.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeFromCart(ProductModel product) {
    final index = cartItems.indexWhere((item) => item.product.id == product.id);
    if (index < 0) {
      return;
    }

    if (cartItems[index].quantity > 1) {
      cartItems[index].quantity -= 1;
    } else {
      cartItems.removeAt(index);
    }
    notifyListeners();
  }

  void removeCartLine(String productId) {
    cartItems.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateCustomer(CustomerModel? customer) {
    selectedCustomer = customer;
    previousBalanceUsed = 0;
    notifyListeners();
  }

  double get subTotal => cartItems.fold(
      0, (sum, item) => sum + (item.product.price * item.quantity));

  double get itemDiscountTotal =>
      cartItems.fold(0, (sum, item) => sum + (item.discount * item.quantity));

  double get taxAmount =>
      ((subTotal - itemDiscountTotal - invoiceDiscount) * taxPercent) / 100;

  double get grandTotal =>
      subTotal - itemDiscountTotal - invoiceDiscount + taxAmount;

  double get dueAmount =>
      (grandTotal - previousBalanceUsed - paidAmount).clamp(0, double.infinity);

  Future<void> checkout() async {
    if (cartItems.isEmpty) {
      statusMessage = 'Add products before checkout.';
      notifyListeners();
      return;
    }

    setBusy(true);
    statusMessage = null;
    notifyListeners();

    try {
      final invoice = await _posService.createInvoice(
        customerId: selectedCustomer?.id,
        paymentMethod: paymentMethod,
        paidAmount: paidAmount,
        discount: invoiceDiscount,
        taxPercent: taxPercent,
        previousBalanceUsed: previousBalanceUsed,
        items: cartItems
            .map(
              (item) => {
                'product': item.product.id,
                'quantity': item.quantity,
                'discount': item.discount,
                'taxPercent': item.product.taxPercent,
              },
            )
            .toList(),
      );
      _handleSuccess(invoice);
      await loadData();
    } catch (error) {
      statusMessage = error.toString();
      notifyListeners();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void _handleSuccess(InvoiceModel invoice) {
    statusMessage =
        'Invoice ${invoice.invoiceNumber} generated. Due: ${invoice.dueAmount.toStringAsFixed(2)} | GST: ${invoice.gstNumber}';
    cartItems.clear();
    paidAmount = 0;
    previousBalanceUsed = 0;
    invoiceDiscount = 0;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
