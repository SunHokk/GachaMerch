// lib/screens/resource_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import 'add_edit_resource_screen.dart';

class ResourceDetailScreen extends StatelessWidget {
  final ResourceModel resource;
  const ResourceDetailScreen({super.key, required this.resource});

  static const Map<String, Color> _typeColors = {
    'character': Color(0xFF7B61FF),
    'weapon': Color(0xFFFF6B6B),
    'lightcone': Color(0xFFFFD166),
    'material': Color(0xFF00D4FF),
    'consumable': Color(0xFF2ECC71),
  };

  @override
  Widget build(BuildContext context) {
    final color = _typeColors[resource.type] ?? const Color(0xFF7B61FF);
    final auth = context.watch<AuthProvider>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(resource.name),
        actions: [
          if (auth.isAdmin)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditResourceScreen(resource: resource),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image
            resource.image != null
                ? Image.network(
                    resource.image!,
                    width: double.infinity,
                    height: 260,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _heroPlaceholder(color),
                  )
                : _heroPlaceholder(color),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge tipe
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: color),
                    ),
                    child: Text(
                      resource.type.toUpperCase(),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    resource.name,
                    style: Theme.of(
                      context,
                    ).textTheme.displayMedium?.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 16),

                  // Harga & stok
                  Row(
                    children: [
                      _StatCard(
                        label: 'HARGA',
                        value: '\$${resource.price.toStringAsFixed(2)}',
                        color: const Color(0xFFFFD166),
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'STOK',
                        value: resource.stock.toString(),
                        color: resource.stock > 0
                            ? const Color(0xFF2ECC71)
                            : const Color(0xFFFF6B6B),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Deskripsi
                  Text(
                    'DESKRIPSI',
                    style: TextStyle(
                      color: colors.secondary,
                      letterSpacing: 2,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    resource.description ?? 'Tidak ada deskripsi.',
                    style: const TextStyle(
                      color: Color(0xFFB0B8D8),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Tombol tambah ke keranjang (user saja)
                  if (!auth.isAdmin)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: resource.stock > 0
                            ? () => _showCartSheet(context)
                            : null,
                        icon: const Icon(Icons.shopping_cart_outlined),
                        label: Text(
                          resource.stock > 0
                              ? 'TAMBAH KE KERANJANG'
                              : 'STOK HABIS',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroPlaceholder(Color color) => Container(
    height: 260,
    color: color.withOpacity(0.1),
    child: Center(child: Icon(Icons.star_rounded, color: color, size: 80)),
  );

  void _showCartSheet(BuildContext context) {
    int qty = 1;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141829),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3561),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Tambah ke Keranjang',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                resource.name,
                style: const TextStyle(color: Color(0xFFB0B8D8)),
              ),
              const SizedBox(height: 24),

              // Pilih jumlah
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _QtyBtn(
                    icon: Icons.remove,
                    onTap: () {
                      if (qty > 1) setSheet(() => qty--);
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      '$qty',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _QtyBtn(
                    icon: Icons.add,
                    onTap: () {
                      if (qty < resource.stock) setSheet(() => qty++);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Subtotal: \$${(resource.price * qty).toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFFFFD166),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    final cart = context.read<CartProvider>();
                    final ok = await cart.addItem(resource.id, qty);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? '✅ Ditambahkan ke keranjang!'
                                : cart.error ?? 'Gagal.',
                          ),
                          backgroundColor: ok
                              ? const Color(0xFF2ECC71)
                              : const Color(0xFFFF6B6B),
                        ),
                      );
                    }
                  },
                  child: const Text('KONFIRMASI'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF1C2240),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2D3561)),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    ),
  );
}
