import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/cart_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/common_widgets.dart';
import 'package:intl/intl.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final ApiService _api = ApiService();
  bool _isCheckingOut = false;

  Future<void> _checkout() async {
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) return;

    setState(() => _isCheckingOut = true);
    try {
      await _api.post(AppConstants.ordersEndpoint, {
        'cart': cart.toOrderPayload(),
      });
      cart.clearCart();
      if (mounted) {
        _showSuccessDialog();
      }
    } on ApiException catch (e) {
      if (mounted) _showError(e.message);
    } catch (_) {
      if (mounted) _showError('Checkout failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isCheckingOut = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: AppTheme.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: AppTheme.successGreen, size: 40),
              ),
              const SizedBox(height: 20),
              const Text('Order Placed!', style: AppTheme.pageTitle),
              const SizedBox(height: 8),
              Text(
                'Your galactic resources are on their way, Trailblazer!',
                style: AppTheme.bodyText,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GoldButton(
                label: 'CONTINUE SHOPPING',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: AppTheme.bodyText.copyWith(color: AppTheme.errorRed)),
      backgroundColor: AppTheme.surfaceCard,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Container(
      decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: cart.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.shopping_cart_outlined,
              title: 'Your Cart is Empty',
              subtitle: 'Add some galactic resources or light cones to get started!',
            )
          : Stack(
              children: [
                Column(
                  children: [
                    // Cart items
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                        itemCount: cart.items.length,
                        itemBuilder: (_, i) => _CartItemCard(
                          item: cart.items[i],
                          onRemove: () => cart.removeItem(
                              cart.items[i].itemId, cart.items[i].itemType),
                          onIncrement: () => cart.increment(
                              cart.items[i].itemId, cart.items[i].itemType),
                          onDecrement: () => cart.decrement(
                              cart.items[i].itemId, cart.items[i].itemType),
                        ),
                      ),
                    ),
                  ],
                ),

                // Bottom checkout bar
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildCheckoutBar(cart),
                ),

                // Loading overlay
                if (_isCheckingOut)
                  const LoadingOverlay(message: 'Processing your order...'),
              ],
            ),
    );
  }

  Widget _buildCheckoutBar(CartProvider cart) {
    final total = NumberFormat.currency(symbol: '\$').format(cart.totalAmount);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryMid,
        border: Border(
          top: BorderSide(color: AppTheme.surfaceDivider.withOpacity(0.5)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Summary row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total (${cart.itemCount} items)',
                      style: AppTheme.captionText),
                  Text(total, style: AppTheme.priceText.copyWith(fontSize: 20)),
                ],
              ),
              GoldButton(
                label: 'CHECKOUT',
                onPressed: _isCheckingOut ? null : _checkout,
                isLoading: _isCheckingOut,
                width: 160,
                icon: Icons.payment_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onRemove;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _CartItemCard({
    required this.item,
    required this.onRemove,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = NumberFormat.currency(symbol: '\$').format(item.subtotal);
    final unitPrice = NumberFormat.currency(symbol: '\$').format(item.unitPrice);
    final isNetwork = item.image.startsWith('http');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.surfaceDivider, width: 0.5),
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
            child: Container(
              width: 80,
              height: 90,
              color: AppTheme.primaryLight,
              child: isNetwork
                  ? CachedNetworkImage(
                      imageUrl: item.image,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const Icon(
                          Icons.auto_awesome, color: AppTheme.accentGold),
                    )
                  : Image.asset(
                      AppConstants.getResourceImage(item.name),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.auto_awesome, color: AppTheme.accentGold),
                    ),
            ),
          ),

          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.name,
                            style: AppTheme.cardTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ),
                      IconButton(
                        onPressed: onRemove,
                        icon: const Icon(Icons.close_rounded,
                            color: AppTheme.errorRed, size: 18),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('$unitPrice each', style: AppTheme.captionText),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      QuantityStepper(
                        quantity: item.quantity,
                        onIncrement: onIncrement,
                        onDecrement: onDecrement,
                      ),
                      const Spacer(),
                      Text(subtotal,
                          style: AppTheme.priceText.copyWith(fontSize: 15)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}