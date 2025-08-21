// lib/providers/app_state.dart
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';

class AppState extends ChangeNotifier {
  final CartService _cartService = CartService();

  // حالة السلة
  List<CartItem> get cartItems => CartService.getItems();
  double get cartTotal {
    return CartService.getItems().fold(0, (sum, item) => sum + item.totalPrice);
  }

  // إضافة عنصر للسلة
  /// إضافة عنصر للسلة
  ///
  /// [product] هو المنتج المراد إضافته للسلة
  /// [quantity] هو الكمية المراد إضافتها، والتي تكون 1 كمية افتراضية
  void addToCart(Product product, {int quantity = 1}) {
    // إضافة عنصر للسلة
    CartService.addItem(CartItem(product: product, quantity: quantity));
    // إعلام المكونات الأخرى بالتغيير
    notifyListeners();
  }

  // إزالة عنصر من السلة
  void removeFromCart(String productId) {
    CartService.removeItem(productId);
    notifyListeners();
  }

  // مسح السلة بالكامل
  void clearCart() {
    CartService.clear(); // Call the static method on the class
    notifyListeners();
  }

  // إمكانية توسيعها لاحقًا لإدارة المستخدم، المنتجات، الطلبات، وغيرها
}
