import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../models/cart_item_model.dart';
import '../utils/theme.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng'),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cartProvider, child) {
              if (cartProvider.itemCount > 0) {
                return TextButton.icon(
                  onPressed: () => _showClearCartDialog(context),
                  icon: const Icon(Icons.clear_all, color: Colors.red),
                  label: const Text(
                    'Xóa tất cả',
                    style: TextStyle(color: Colors.red),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer2<CartProvider, ProductProvider>(
        builder: (context, cartProvider, productProvider, child) {
          // Sync cart with current product data every time the widget rebuilds
          WidgetsBinding.instance.addPostFrameCallback((_) {
            cartProvider.syncWithProducts(productProvider.products);
          });

          if (cartProvider.cartItems.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: AppTheme.subtitleColor,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Giỏ hàng trống',
                    style: AppStyles.heading2,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Thêm sản phẩm vào giỏ để bắt đầu mua sắm',
                    style: AppStyles.body2,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  itemCount: cartProvider.cartItems.length,
                  itemBuilder: (context, index) {
                    final cartItem = cartProvider.cartItems[index];
                    return CartItemCard(cartItem: cartItem);
                  },
                ),
              ),
              _buildCartSummary(cartProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartSummary(CartProvider cartProvider) {
    return Builder(
      builder: (context) => Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          final availableTotalPrice = cartProvider
              .getTotalPriceForAvailableProducts(productProvider.products);
          
          return Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.2),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tổng cộng:',
                      style: AppStyles.heading2,
                    ),
                    Text(
                      '\$${availableTotalPrice.toStringAsFixed(2)}',
                      style: AppStyles.price.copyWith(fontSize: 24),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: Implement checkout functionality
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Hẹn thầy ở PT3 !'),
                          backgroundColor: AppTheme.accentColor,
                        ),
                      );
                    },
                    child: const Text('Thanh toán'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showClearCartDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xóa giỏ hàng'),
          content:
              const Text('Bạn có chắc muốn xóa tất cả sản phẩm khỏi giỏ hàng?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                context.read<CartProvider>().clearCart();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã xóa tất cả sản phẩm khỏi giỏ hàng'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Xóa tất cả'),
            ),
          ],
        );
      },
    );
  }
}

class CartItemCard extends StatelessWidget {
  final CartItem cartItem;

  const CartItemCard({super.key, required this.cartItem});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140, // Increased height for cart item
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.cardPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[200],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: cartItem.product.image,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    errorWidget: (context, url, error) => const Center(
                      child: Icon(Icons.broken_image, size: 32),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Product Details
              Expanded(
                child: Consumer<ProductProvider>(
                  builder: (context, productProvider, child) {
                    final isAvailable = productProvider.products
                        .any((p) => p.id == cartItem.product.id);
                    
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAvailable
                              ? cartItem.product.title
                              : 'Sản phẩm không có sẵn',
                          style: AppStyles.body1.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isAvailable ? null : Colors.grey,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAvailable ? cartItem.product.category : '',
                          style: AppStyles.caption.copyWith(
                            color: isAvailable ? null : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isAvailable
                              ? '\$${cartItem.product.price.toStringAsFixed(2)}'
                              : 'N/A',
                          style: AppStyles.price.copyWith(
                            color: isAvailable ? null : Colors.grey,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Quantity Controls and Remove
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: () => _showRemoveDialog(context),
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const Spacer(),
                  Consumer<ProductProvider>(
                    builder: (context, productProvider, child) {
                      final isAvailable = productProvider.products
                          .any((p) => p.id == cartItem.product.id);
                      
                      return Row(
                        children: [
                          IconButton(
                            onPressed: isAvailable
                                ? () {
                                    context
                                        .read<CartProvider>()
                                        .decreaseQuantity(cartItem.product.id);
                                  }
                                : null,
                            icon: Icon(
                              Icons.remove,
                              color: isAvailable ? null : Colors.grey,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppTheme.borderColor),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${cartItem.quantity}',
                              style: AppStyles.body1.copyWith(
                                color: isAvailable ? null : Colors.grey,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: isAvailable
                                ? () {
                                    context
                                        .read<CartProvider>()
                                        .increaseQuantity(cartItem.product.id);
                                  }
                                : null,
                            icon: Icon(
                              Icons.add,
                              color: isAvailable ? null : Colors.grey,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 4), // Reduced spacing
                  Consumer<ProductProvider>(
                    builder: (context, productProvider, child) {
                      final isAvailable = productProvider.products
                          .any((p) => p.id == cartItem.product.id);
                      
                      return Flexible(
                        child: Text(
                          isAvailable
                              ? '\$${cartItem.totalPrice.toStringAsFixed(2)}'
                              : 'N/A',
                          style: AppStyles.price.copyWith(
                            fontSize: 14,
                            color: isAvailable ? null : Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRemoveDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xóa sản phẩm'),
          content: Text(
              'Bạn có chắc muốn xóa "${cartItem.product.title}" khỏi giỏ hàng?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                context
                    .read<CartProvider>()
                    .removeFromCart(cartItem.product.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Đã xóa "${cartItem.product.title}" khỏi giỏ hàng'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );
  }
}
