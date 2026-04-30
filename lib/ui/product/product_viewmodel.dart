import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../app/app.locator.dart';
import '../../core/model/category_model.dart';
import '../../core/model/product_model.dart';
import '../../services/category_service.dart';
import '../../services/product_service.dart';

class ProductViewModel extends BaseViewModel {
  ProductViewModel() {
    initialize();
  }

  final _productService = locator<ProductService>();
  final _categoryService = locator<CategoryService>();

  final nameController = TextEditingController();
  final priceController = TextEditingController(text: '0');
  final stockController = TextEditingController(text: '0');
  final barcodeController = TextEditingController();
  final imageController = TextEditingController();
  final taxPercentController = TextEditingController(text: '0');

  List<ProductModel> products = [];
  List<CategoryModel> categories = [];
  String? selectedCategoryId;
  String? statusMessage;
  String? editingProductId;
  bool isDeleting = false;

  bool get isEditing => editingProductId != null;

  Future<void> initialize() async {
    setBusy(true);
    notifyListeners();
    try {
      categories = await _categoryService.fetchCategories();
      products = await _productService.fetchProducts();
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  Future<void> refreshData() async {
    setBusy(true);
    notifyListeners();
    try {
      categories = await _categoryService.fetchCategories();
      products = await _productService.fetchProducts();
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void startEditing(ProductModel product) {
    editingProductId = product.id;
    nameController.text = product.name;
    priceController.text = product.price.toString();
    stockController.text = product.stock.toString();
    barcodeController.text = product.barcode;
    imageController.text = product.image;
    taxPercentController.text = product.taxPercent.toString();
    selectedCategoryId = product.category?.id;
    statusMessage = null;
    notifyListeners();
  }

  void resetForm() {
    editingProductId = null;
    nameController.clear();
    priceController.text = '0';
    stockController.text = '0';
    barcodeController.clear();
    imageController.clear();
    taxPercentController.text = '0';
    selectedCategoryId = null;
    statusMessage = null;
    notifyListeners();
  }

  Future<void> saveProduct() async {
    setBusy(true);
    statusMessage = null;
    notifyListeners();

    try {
      final payload = _productPayload();
      if (isEditing) {
        await _productService.updateProduct(
          id: editingProductId!,
          name: payload.name,
          price: payload.price,
          stock: payload.stock,
          barcode: payload.barcode,
          image: payload.image,
          taxPercent: payload.taxPercent,
          categoryId: payload.categoryId,
        );
        statusMessage = 'Product updated successfully.';
      } else {
        await _productService.createProduct(
          name: payload.name,
          price: payload.price,
          stock: payload.stock,
          barcode: payload.barcode,
          image: payload.image,
          taxPercent: payload.taxPercent,
          categoryId: payload.categoryId,
        );
        statusMessage = 'Product created successfully.';
      }
      resetForm();
      await refreshData();
    } catch (error) {
      statusMessage = error.toString();
      setBusy(false);
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String id) async {
    isDeleting = true;
    statusMessage = null;
    notifyListeners();

    try {
      await _productService.deleteProduct(id);
      if (editingProductId == id) {
        resetForm();
      }
      statusMessage = 'Product deleted successfully.';
      await refreshData();
    } catch (error) {
      statusMessage = error.toString();
      isDeleting = false;
      notifyListeners();
    } finally {
      isDeleting = false;
      notifyListeners();
    }
  }

  _ProductFormPayload _productPayload() {
    return _ProductFormPayload(
      name: nameController.text.trim(),
      price: double.tryParse(priceController.text.trim()) ?? 0,
      stock: int.tryParse(stockController.text.trim()) ?? 0,
      barcode: barcodeController.text.trim(),
      image: imageController.text.trim(),
      taxPercent: double.tryParse(taxPercentController.text.trim()) ?? 0,
      categoryId: selectedCategoryId,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    barcodeController.dispose();
    imageController.dispose();
    taxPercentController.dispose();
    super.dispose();
  }
}

class _ProductFormPayload {
  const _ProductFormPayload({
    required this.name,
    required this.price,
    required this.stock,
    required this.barcode,
    required this.image,
    required this.taxPercent,
    required this.categoryId,
  });

  final String name;
  final double price;
  final int stock;
  final String barcode;
  final String image;
  final double taxPercent;
  final String? categoryId;
}
