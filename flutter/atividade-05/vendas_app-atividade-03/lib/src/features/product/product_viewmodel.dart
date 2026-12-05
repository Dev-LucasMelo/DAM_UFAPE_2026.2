import 'package:flutter/material.dart';
import 'package:vendas_app/src/data/repositories/product/product_repository.dart';
import 'package:vendas_app/src/models/product_model.dart';

enum ProductSortOption {
  nameAsc,
  nameDesc,
  priceAsc,
  priceDesc,
}

class ProductViewModel extends ChangeNotifier {
  final ProductRepository _repository;

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  
  bool _isLoading = false;
  String _currentCategory = 'Todos';
  ProductSortOption? _sortOption;

  ProductViewModel(this._repository);

  List<ProductModel> get products => _filteredProducts;
  bool get isLoading => _isLoading;
  String get currentCategory => _currentCategory;
  ProductSortOption? get sortOption => _sortOption;
  
  List<String> get categories {
    final cats = _allProducts.map((p) => p.category).toSet().toList();
    cats.insert(0, 'Todos');
    return cats;
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    _allProducts = await _repository.getAll();
    _applyFilters();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct(ProductModel product) async {
    await _repository.add(product);
    await loadProducts();
  }

  Future<void> toggleFavorite(String productId) async {
    final index = _allProducts.indexWhere((p) => p.id == productId);
    if (index != -1) {
      final product = _allProducts[index];
      final updatedProduct = product.copyWith(isFavorite: !product.isFavorite);
      await _repository.update(updatedProduct);
      await loadProducts();
    }
  }

  void filterByCategory(String category) {
    _currentCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void sortBy(ProductSortOption? option) {
    _sortOption = option;
    _applyFilters();
    notifyListeners();
  }

  void sortByName({bool ascending = true}) {
    sortBy(ascending ? ProductSortOption.nameAsc : ProductSortOption.nameDesc);
  }

  void sortByPrice({bool ascending = true}) {
    sortBy(ascending ? ProductSortOption.priceAsc : ProductSortOption.priceDesc);
  }

  void _applyFilters() {
    final List<ProductModel> filtered;
    if (_currentCategory == 'Todos') {
      filtered = List.from(_allProducts);
    } else {
      filtered = _allProducts.where((p) => p.category == _currentCategory).toList();
    }

    switch (_sortOption) {
      case ProductSortOption.nameAsc:
        filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case ProductSortOption.nameDesc:
        filtered.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
      case ProductSortOption.priceAsc:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case ProductSortOption.priceDesc:
        filtered.sort((a, b) => b.price.compareTo(a.price));
      case null:
        break;
    }

    _filteredProducts = filtered;
  }
}