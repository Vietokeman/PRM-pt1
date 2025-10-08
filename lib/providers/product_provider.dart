import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  List<String> _categories = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;

  // To track locally added/edited products that don't exist on the API
  List<Product> _localProducts = [];
  int _nextLocalId = 1000; // Start local IDs from 1000 to avoid conflicts

  // Cache for API responses
  List<Product>? _cachedApiProducts;
  List<String>? _cachedApiCategories;
  DateTime? _cacheTimestamp;
  static const Duration _cacheDuration = Duration(minutes: 5); // Cache for 5 minutes

  // Clear cache when local products are modified
  void _clearCache() {
    _cachedApiProducts = null;
    _cachedApiCategories = null;
    _cacheTimestamp = null;
  }

  List<Product> get products => _filteredProducts;
  List<String> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load local products from storage
  Future<void> _loadLocalProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localProductsJson = prefs.getString('local_products');
      if (localProductsJson != null) {
        final List<dynamic> localProductsList = json.decode(localProductsJson);
        _localProducts =
            localProductsList.map((json) => Product.fromJson(json)).toList();

        // Update next local ID to avoid conflicts
        if (_localProducts.isNotEmpty) {
          _nextLocalId =
              _localProducts.map((p) => p.id).reduce((a, b) => a > b ? a : b) +
                  1;
        }
      }
    } catch (e) {
      debugPrint('Error loading local products: $e');
    }
  }

  // Save local products to storage
  Future<void> _saveLocalProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localProductsJson = json.encode(
        _localProducts.map((product) => product.toJson()).toList(),
      );
      await prefs.setString('local_products', localProductsJson);
    } catch (e) {
      debugPrint('Error saving local products: $e');
    }
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load local products first
      await _loadLocalProducts();

      // Check if we have valid cached data
      final now = DateTime.now();
      final hasValidCache = _cachedApiProducts != null && 
                           _cachedApiCategories != null && 
                           _cacheTimestamp != null &&
                           now.difference(_cacheTimestamp!) < _cacheDuration;

      List<Product> apiProducts;
      List<String> apiCategories;

      if (hasValidCache) {
        // Use cached data
        apiProducts = _cachedApiProducts!;
        apiCategories = _cachedApiCategories!;
      } else {
        // Fetch from API in parallel for better performance
        final results = await Future.wait([
          ApiService.fetchProducts(),
          ApiService.fetchCategories(),
        ]);

        apiProducts = results[0] as List<Product>;
        apiCategories = results[1] as List<String>;

        // Update cache
        _cachedApiProducts = apiProducts;
        _cachedApiCategories = apiCategories;
        _cacheTimestamp = now;
      }

      // Combine API products with local products
      _products = [...apiProducts, ..._localProducts];

      // Combine categories
      final localCategories = _localProducts
          .map((p) => p.category)
          .toSet(); // Use Set to avoid duplicates
      
      // Combine and remove duplicates
      final allCategories = <String>{...apiCategories, ...localCategories};
      _categories = ['All', ...allCategories.toList()..sort()];

      _applyFilters();
    } catch (e) {
      // If API fails but we have cached data, use it
      if (_cachedApiProducts != null && _cachedApiCategories != null) {
        _products = [..._cachedApiProducts!, ..._localProducts];
        final localCategories = _localProducts.map((p) => p.category).toSet();
        final allCategories = <String>{..._cachedApiCategories!, ...localCategories};
        _categories = ['All', ...allCategories.toList()..sort()];
        _applyFilters();
        _error = 'Using cached data. Could not refresh from server.';
      } else if (_localProducts.isNotEmpty) {
        // If no cache but have local products
        _products = [..._localProducts];
        final localCategories = _localProducts.map((p) => p.category).toSet();
        _categories = ['All', ...localCategories.toList()..sort()];
        _applyFilters();
        _error = 'Could not load API products, showing local products only.';
      } else {
        _error = 'Failed to load products. Please check your internet connection.';
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Product?> fetchProductById(int id) async {
    try {
      final product = await ApiService.fetchProductById(id);
      return product;
    } catch (e) {
      _error = 'Failed to load product: $e';
      notifyListeners();
      return null;
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      // Create a new product with a local ID
      final newProduct = product.copyWith(id: _nextLocalId++);

      // Add to local products list
      _localProducts.add(newProduct);

      // Add to main products list
      _products.add(newProduct);

      // Update categories if needed (avoid duplicates)
      if (!_categories.contains(newProduct.category)) {
        _categories.add(newProduct.category);
        _categories.sort(); // Keep categories sorted
      }

      // Save to storage
      await _saveLocalProducts();

      // Clear cache since we modified local data
      _clearCache();

      _applyFilters();
      notifyListeners();

      // Try to call API in background (won't actually persist with Fake Store API)
      try {
        await ApiService.addProduct(product);
      } catch (e) {
        // Ignore API errors for local functionality
        debugPrint('API add failed (expected with Fake Store API): $e');
      }
    } catch (e) {
      _error = 'Failed to add product: $e';
      notifyListeners();
      rethrow; // Re-throw to let UI handle the error
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      final mainIndex = _products.indexWhere((p) => p.id == product.id);
      final localIndex = _localProducts.indexWhere((p) => p.id == product.id);
      
      if (localIndex != -1) {
        // It's a local product - update both lists
        _products[mainIndex] = product;
        _localProducts[localIndex] = product;
        await _saveLocalProducts();
      } else if (mainIndex != -1) {
        // It's an API product - create a new local copy for editing
        final editedProduct = product.copyWith(id: _nextLocalId++);
        
        // Remove the original API product
        _products.removeAt(mainIndex);
        
        // Add the edited version as a local product
        _localProducts.add(editedProduct);
        _products.add(editedProduct);
        await _saveLocalProducts();
      }
      
      // Update categories if needed (avoid duplicates)
      if (!_categories.contains(product.category)) {
        _categories.add(product.category);
        _categories.sort(); // Keep categories sorted
      }
      
      _applyFilters();
      notifyListeners();
      
      // Clear cache since we modified local data
      _clearCache();
      
      // Try to call API in background (won't actually persist with Fake Store API)
      try {
        await ApiService.updateProduct(product);
      } catch (e) {
        // Ignore API errors for local functionality
        debugPrint('API update failed (expected with Fake Store API): $e');
      }
    } catch (e) {
      _error = 'Failed to update product: $e';
      notifyListeners();
      rethrow; // Re-throw to let UI handle the error
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      // Check if it's a local product before removing
      final isLocalProduct = _localProducts.any((p) => p.id == id);

      // Remove from both lists
      _products.removeWhere((product) => product.id == id);
      _localProducts.removeWhere((product) => product.id == id);

      // Save to storage if it was a local product
      if (isLocalProduct) {
        await _saveLocalProducts();
      }

      // Clear cache since we modified local data
      _clearCache();

      _applyFilters();
      notifyListeners();

      // Try to call API in background (won't actually persist with Fake Store API)
      try {
        await ApiService.deleteProduct(id);
      } catch (e) {
        // Ignore API errors for local functionality
        debugPrint('API delete failed (expected with Fake Store API): $e');
      }
    } catch (e) {
      _error = 'Failed to delete product: $e';
      notifyListeners();
    }
  }

  void toggleFavorite(int id) {
    final index = _products.indexWhere((product) => product.id == id);
    if (index != -1) {
      _products[index] = _products[index].copyWith(
        isFavorite: !_products[index].isFavorite,
      );
      // Note: FakeStore API doesn't support favorite field, so we only update locally
      _applyFilters();
      notifyListeners();
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _applyFilters() {
    List<Product> filtered = List.from(_products);

    // Apply category filter
    if (_selectedCategory != 'All') {
      filtered = filtered
          .where((product) => product.category == _selectedCategory)
          .toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((product) =>
              product.title
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              product.description
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              product.category
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    }

    _filteredProducts = filtered;
  }

  List<Product> get favoriteProducts =>
      _products.where((product) => product.isFavorite).toList();
}
