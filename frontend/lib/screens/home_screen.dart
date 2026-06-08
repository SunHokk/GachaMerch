// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/resource_provider.dart';
import '../providers/cart_provider.dart';
import 'resource_detail_screen.dart';
import 'add_edit_resource_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  String? _selectedType;
  final _searchCtrl = TextEditingController();

  final List<String> _types = [
    'character',
    'weapon',
    'lightcone',
    'material',
    'consumable',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResourceProvider>().fetchResources();
      context.read<CartProvider>().fetchCart();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyFilter(String? type) {
    setState(() => _selectedType = type);
    context.read<ResourceProvider>().fetchResources(
          type: type,
          search:
              _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
        );
  }

  void _doSearch(String query) {
    context.read<ResourceProvider>().fetchResources(
          type: _selectedType,
          search: query.trim().isEmpty ? null : query.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('✦ HONKAI STAR RETAIL'),
        actions: [
          // Cart icon + badge
          if (_navIndex == 0)
            Consumer<CartProvider>(
              builder: (_, cart, __) => Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () => setState(() => _navIndex = 1),
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: colors.secondary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          cart.itemCount.toString(),
                          style: const TextStyle(
                            color: Color(0xFF0A0E1A),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),

      // ── Bottom Navigation Bar ──────────────────────────
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.apps_rounded),
            label: 'Katalog',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profil',
          ),
        ],
      ),

      // ── FAB Admin ──────────────────────────────────────
      floatingActionButton: auth.isAdmin && _navIndex == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddEditResourceScreen(),
                ),
              ).then(
                (_) => context.read<ResourceProvider>().fetchResources(),
              ),
              tooltip: 'Tambah Resource',
              child: const Icon(Icons.add),
            )
          : null,

      // ── Body ───────────────────────────────────────────
      body: IndexedStack(
        index: _navIndex,
        children: [
          // Tab 0: Katalog
          _CatalogTab(
            types: _types,
            selectedType: _selectedType,
            searchCtrl: _searchCtrl,
            onFilterChange: _applyFilter,
            onSearch: _doSearch,
          ),
          // Tab 1: Keranjang
          const CartScreen(),
          // Tab 2: Profil (menampilkan token)
          const ProfileScreen(),
        ],
      ),
    );
  }
}

// ── Catalog Tab ───────────────────────────────────────────────
class _CatalogTab extends StatelessWidget {
  final List<String> types;
  final String? selectedType;
  final TextEditingController searchCtrl;
  final ValueChanged<String?> onFilterChange;
  final ValueChanged<String> onSearch;

  const _CatalogTab({
    required this.types,
    required this.selectedType,
    required this.searchCtrl,
    required this.onFilterChange,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResourceProvider>();
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            controller: searchCtrl,
            onSubmitted: onSearch,
            decoration: InputDecoration(
              hintText: 'Cari resource...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                icon: const Icon(Icons.send_rounded),
                onPressed: () => onSearch(searchCtrl.text),
              ),
            ),
          ),
        ),

        // Filter chips
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            children: [
              _FilterChip(
                label: 'Semua',
                selected: selectedType == null,
                onTap: () => onFilterChange(null),
              ),
              ...types.map(
                (t) => _FilterChip(
                  label: t[0].toUpperCase() + t.substring(1),
                  selected: selectedType == t,
                  onTap: () => onFilterChange(t == selectedType ? null : t),
                ),
              ),
            ],
          ),
        ),

        // Grid
        Expanded(
          child: provider.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(Color(0xFF7B61FF)),
                  ),
                )
              : provider.error != null
                  ? Center(
                      child: Text(
                        provider.error!,
                        style: TextStyle(color: colors.error),
                      ),
                    )
                  : provider.resources.isEmpty
                      ? const Center(
                          child: Text('Tidak ada resource.'),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.68,
                          ),
                          itemCount: provider.resources.length,
                          itemBuilder: (_, i) => _ResourceCard(
                            resource: provider.resources[i],
                          ),
                        ),
        ),
      ],
    );
  }
}

// ── Resource Card ─────────────────────────────────────────────
class _ResourceCard extends StatelessWidget {
  final ResourceModel resource;
  const _ResourceCard({required this.resource});

  static const Map<String, Color> _typeColors = {
    'character': Color(0xFF7B61FF),
    'weapon': Color(0xFFFF6B6B),
    'lightcone': Color(0xFFFFD166),
    'material': Color(0xFF00D4FF),
    'consumable': Color(0xFF2ECC71),
  };

  static const Map<String, IconData> _typeIcons = {
    'character': Icons.person_rounded,
    'weapon': Icons.flash_on_rounded,
    'lightcone': Icons.light_mode_rounded,
    'material': Icons.diamond_rounded,
    'consumable': Icons.local_pharmacy_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final color = _typeColors[resource.type] ?? const Color(0xFF7B61FF);
    final icon = _typeIcons[resource.type] ?? Icons.star_rounded;
    final auth = context.watch<AuthProvider>();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResourceDetailScreen(resource: resource),
        ),
      ).then((_) => context.read<ResourceProvider>().fetchResources()),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF141829),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(11),
              ),
              child: resource.image != null
                  ? Image.network(
                      resource.image!,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(color, icon),
                    )
                  : _placeholder(color, icon),
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge tipe
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: color.withOpacity(0.5)),
                    ),
                    child: Text(
                      resource.type.toUpperCase(),
                      style: TextStyle(
                        color: color,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    resource.name,
                    style: const TextStyle(
                      color: Color(0xFFE8EAFF),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${resource.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Color(0xFFFFD166),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '×${resource.stock}',
                        style: const TextStyle(
                          color: Color(0xFF7880A8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),

                  // Tombol admin
                  if (auth.isAdmin) ...[
                    const SizedBox(height: 6),
                    Row(children: [
                      _AdminBtn(
                        icon: Icons.edit_outlined,
                        color: const Color(0xFF00D4FF),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddEditResourceScreen(
                              resource: resource,
                            ),
                          ),
                        ).then(
                          (_) =>
                              context.read<ResourceProvider>().fetchResources(),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _AdminBtn(
                        icon: Icons.delete_outline,
                        color: const Color(0xFFFF6B6B),
                        onTap: () => _confirmDelete(context),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(Color color, IconData icon) => Container(
        height: 120,
        color: color.withOpacity(0.1),
        child: Center(child: Icon(icon, color: color, size: 48)),
      );

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141829),
        title:
            const Text('Hapus Resource', style: TextStyle(color: Colors.white)),
        content: Text('Hapus "${resource.name}"?',
            style: const TextStyle(color: Color(0xFFB0B8D8))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child:
                const Text('Hapus', style: TextStyle(color: Color(0xFFFF6B6B))),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<ResourceProvider>().deleteResource(resource.id);
    }
  }
}

class _AdminBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _AdminBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: color.withOpacity(0.4)),
          ),
          child: Icon(icon, color: color, size: 14),
        ),
      );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? colors.primary.withOpacity(0.2)
              : const Color(0xFF1C2240),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? colors.primary : const Color(0xFF2D3561),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? colors.primary : const Color(0xFFB0B8D8),
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
