import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../app/app.locator.dart';
import '../../core/model/category_model.dart';
import '../../services/category_service.dart';

class CategoryViewModel extends BaseViewModel {
  CategoryViewModel() {
    loadCategories();
  }

  final _categoryService = locator<CategoryService>();

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();

  List<CategoryModel> categories = [];
  String? statusMessage;
  String? editingCategoryId;
  bool isDeleting = false;

  bool get isEditing => editingCategoryId != null;

  Future<void> loadCategories() async {
    setBusy(true);
    notifyListeners();
    try {
      categories = await _categoryService.fetchCategories();
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void startEditing(CategoryModel category) {
    editingCategoryId = category.id;
    nameController.text = category.name;
    descriptionController.text = category.description;
    statusMessage = null;
    notifyListeners();
  }

  void resetForm() {
    editingCategoryId = null;
    nameController.clear();
    descriptionController.clear();
    statusMessage = null;
    notifyListeners();
  }

  Future<void> saveCategory() async {
    setBusy(true);
    statusMessage = null;
    notifyListeners();

    try {
      if (isEditing) {
        await _categoryService.updateCategory(
          id: editingCategoryId!,
          name: nameController.text.trim(),
          description: descriptionController.text.trim(),
        );
        statusMessage = 'Category updated successfully.';
      } else {
        await _categoryService.createCategory(
          name: nameController.text.trim(),
          description: descriptionController.text.trim(),
        );
        statusMessage = 'Category created successfully.';
      }
      resetForm();
      await loadCategories();
    } catch (error) {
      statusMessage = error.toString();
      setBusy(false);
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String id) async {
    isDeleting = true;
    statusMessage = null;
    notifyListeners();

    try {
      await _categoryService.deleteCategory(id);
      if (editingCategoryId == id) {
        resetForm();
      }
      statusMessage = 'Category deleted successfully.';
      await loadCategories();
    } catch (error) {
      statusMessage = error.toString();
      isDeleting = false;
      notifyListeners();
    } finally {
      isDeleting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
