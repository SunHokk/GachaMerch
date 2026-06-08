// lib/screens/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();
    final colors = Theme.of(context).colorScheme;

    if (!auth.isLoggedIn) {
      return const Center(
        child: Text('Silakan login untuk melihat keranjang.'),
      );
    }

    if (cart.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(Color(0xFF7B61FF)),
        ),
      );
    }

    if (cart.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: const Color(0xFF2D3561),
            ),
            const SizedBox(height: 16),
            const Text(
              'Keranjang kosong',
              style: TextStyle(color: Color(0xFF7880A8), fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Telusuri katalog untuk menambah item',
              style: TextStyle(color: Color(0xFF4A5078), fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Daftar item (ListView + Dismissible)
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<CartProvider>().fetchCart(),
            color: colors.primary,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              itemCount: cart.items.length,
              itemBuilder: (_, i) {
                final item = cart.items[i];
                return Dismissible(
                  key: Key('cart_${item.id}'),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) =>
                      context.read<CartProvider>().removeItem(item.id),
                  background: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFF6B6B)),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFFF6B6B),
                    ),
                  ),
                  child: _CartItemCard(item: item),
                );
              },
            ),
          ),
        ),

        // Ringkasan total
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFF141829),
            border: Border(top: BorderSide(color: Color(0xFF1E2440))),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Jumlah Item',
                    style: TextStyle(color: Color(0xFF7880A8)),
                  ),
                  Text(
                    '${cart.itemCount}',
                    style: const TextStyle(color: Color(0xFFE8EAFF)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL',
                    style: TextStyle(
                      color: Color(0xFFE8EAFF),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    '\$${cart.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFFFFD166),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showCheckoutDialog(context),
                  icon: const Icon(Icons.rocket_launch_rounded),
                  label: const Text('CHECKOUT'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showCheckoutDialog(BuildContext context) {
    final cart = context.read<CartProvider>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141829),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF7B61FF)),
        ),
        title: const Text(
          'Konfirmasi Checkout',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Anda akan membeli ${cart.itemCount} item senilai '
          '\$${cart.total.toStringAsFixed(2)}.\n\nLanjutkan?',
          style: const TextStyle(color: Color(0xFFB0B8D8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok = await cart.checkout();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? '🚀 Pembelian berhasil! Terima kasih, Trailblazer!'
                          : cart.error ?? 'Checkout gagal.',
                    ),
                    backgroundColor: ok
                        ? const Color(0xFF2ECC71)
                        : const Color(0xFFFF6B6B),
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            },
            child: const Text('KONFIRMASI'),
          ),
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF141829),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E2440)),
      ),
      child: Row(
        children: [
          // Gambar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF7B61FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: item.image != null
                ? Image.network(
                    item.image!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.star_rounded,
                      color: Color(0xFF7B61FF),
                    ),
                  )
                : const Icon(Icons.star_rounded, color: Color(0xFF7B61FF)),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: Color(0xFFE8EAFF),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${item.price.toStringAsFixed(2)} × ${item.quantity}',
                  style: const TextStyle(
                    color: Color(0xFF7880A8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          Text(
            '\$${item.subtotal.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Color(0xFFFFD166),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
