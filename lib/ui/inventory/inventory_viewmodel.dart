import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../app/app.locator.dart';
import '../../core/model/product_model.dart';
import '../../services/product_service.dart';

class InventoryViewModel extends BaseViewModel {
  InventoryViewModel() {
    loadInventory();
  }

  final _productService = locator<ProductService>();

  final searchController = TextEditingController();
  final quantityController = TextEditingController(text: '1');
  final stockController = TextEditingController(text: '0');
  final noteController = TextEditingController();

  List<ProductModel> items = [];
  ProductModel? selectedProduct;
  bool lowStockOnly = false;
  int totalProducts = 0;
  int totalUnits = 0;
  int lowStockItems = 0;
  double inventoryValue = 0;
  String? statusMessage;
  bool isAdjustingStock = false;

  Future<void> loadInventory() async {
    setBusy(true);
    notifyListeners();
    try {
      final response = await _productService.fetchInventory(
        search: searchController.text.trim(),
        lowStockOnly: lowStockOnly,
      );
      items = response.items;
      totalProducts = response.totalProducts;
      totalUnits = response.totalUnits;
      lowStockItems = response.lowStockItems;
      inventoryValue = response.inventoryValue;
      if (items.isNotEmpty && selectedProduct == null) {
        selectProduct(items.first);
      } else if (selectedProduct != null) {
        final updated =
            items.where((item) => item.id == selectedProduct!.id).toList();
        if (updated.isNotEmpty) {
          selectProduct(updated.first);
        }
      }
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void selectProduct(ProductModel product) {
    selectedProduct = product;
    stockController.text = product.stock.toString();
    quantityController.text = '1';
    noteController.clear();
    notifyListeners();
  }

  void toggleLowStock(bool value) {
    lowStockOnly = value;
    loadInventory();
  }

  Future<void> addStock() async {
    final product = selectedProduct;
    if (product == null) return;
    await _runAdjustment(
        () => _productService.addStock(
              id: product.id,
              quantity: int.tryParse(quantityController.text.trim()) ?? 0,
              note: noteController.text.trim(),
            ),
        'Stock added successfully.');
  }

  Future<void> removeStock() async {
    final product = selectedProduct;
    if (product == null) return;
    await _runAdjustment(
        () => _productService.removeStock(
              id: product.id,
              quantity: int.tryParse(quantityController.text.trim()) ?? 0,
              note: noteController.text.trim(),
            ),
        'Stock removed successfully.');
  }

  Future<void> setStock() async {
    final product = selectedProduct;
    if (product == null) return;
    await _runAdjustment(
        () => _productService.setStock(
              id: product.id,
              stock: int.tryParse(stockController.text.trim()) ?? 0,
              note: noteController.text.trim(),
            ),
        'Stock updated successfully.');
  }

  Future<void> _runAdjustment(
      Future<void> Function() action, String message) async {
    isAdjustingStock = true;
    statusMessage = null;
    notifyListeners();
    try {
      await action();
      statusMessage = message;
      await loadInventory();
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      isAdjustingStock = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    quantityController.dispose();
    stockController.dispose();
    noteController.dispose();
    super.dispose();
  }
}
