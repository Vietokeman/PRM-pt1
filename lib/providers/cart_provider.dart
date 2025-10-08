import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartProvider with ChangeNotifier {
  List<CartItem> _cartItems = [];

  List<CartItem> get cartItems => _cartItems;

  int get itemCount => _cartItems.length;

  int get totalQuantity =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  // Load cart from storage
  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString('cart_items');
      if (cartJson != null) {
        final List<dynamic> cartList = json.decode(cartJson);
        _cartItems = cartList.map((json) => CartItem.fromJson(json)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
    }
  }

  // Save cart to storage
  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = json.encode(
        _cartItems.map((item) => item.toJson()).toList(),
      );
      await prefs.setString('cart_items', cartJson);
    } catch (e) {
      debugPrint('Error saving cart: $e');
    }
  }

  // Add product to cart
  void addToCart(Product product) {
    final existingIndex = _cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex != -1) {
      // Product already in cart, increase quantity
      _cartItems[existingIndex] = _cartItems[existingIndex].copyWith(
        quantity: _cartItems[existingIndex].quantity + 1,
      );
    } else {
      // Add new product to cart
      _cartItems.add(CartItem(product: product));
    }

    _saveCart();
    notifyListeners();
  }

  // Remove product from cart
  void removeFromCart(int productId) {
    _cartItems.removeWhere((item) => item.product.id == productId);
    _saveCart();
    notifyListeners();
  }

  // Update quantity of a product in cart
  void updateQuantity(int productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }

    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      _cartItems[index] = _cartItems[index].copyWith(quantity: quantity);
      _saveCart();
      notifyListeners();
    }
  }

  // Increase quantity by 1
  void increaseQuantity(int productId) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      final newQuantity = _cartItems[index].quantity + 1;
      updateQuantity(productId, newQuantity);
    }
  }

  // Decrease quantity by 1
  void decreaseQuantity(int productId) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      final newQuantity = _cartItems[index].quantity - 1;
      updateQuantity(productId, newQuantity);
    }
  }

  // Clear entire cart
  void clearCart() {
    _cartItems.clear();
    _saveCart();
    notifyListeners();
  }

  // Check if product is in cart
  bool isInCart(int productId) {
    return _cartItems.any((item) => item.product.id == productId);
  }

  // Get quantity of a specific product in cart
  int getQuantity(int productId) {
    final item = _cartItems.firstWhere(
      (item) => item.product.id == productId,
      orElse: () => CartItem(
          product: Product(
              id: 0,
              title: '',
              price: 0,
              description: '',
              category: '',
              image: '',
              rating: Rating(rate: 0, count: 0))),
    );
    return item.product.id == 0 ? 0 : item.quantity;
  }
}
