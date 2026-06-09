import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/resource_model.dart';
import '../../models/cart_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/common_widgets.dart';
import 'package:intl/intl.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  final ApiService _api = ApiService();
  List<ResourceModel> _resources = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', ...AppConstants.resourceCategories];

  @override
  void initState() {
    super.initState();
    _loadResources();
  }

  Future<void> _loadResources() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final endpoint = _selectedCategory == 'All'
          ? AppConstants.resourcesEndpoint
          : '${AppConstants.resourcesEndpoint}?category=${Uri.encodeComponent(_selectedCategory)}';
      final response = await _api.get(endpoint);
      final list = (response['data']['resources'] as List)
          .map((e) => ResourceModel.fromJson(e))
          .toList();
      setState(() { _resources = list; _isLoading = false; });
    } on ApiException catch (e) {
      setState(() { _error = e.message; _isLoading = false; });
    } catch (_) {
      setState(() { _error = 'Failed to load resources.'; _isLoading = false; });
    }
  }

  void _addToCart(ResourceModel resource, int qty) {
    context.read<CartProvider>().addItem(CartItemModel(
      itemId:    resource.id,
      itemType:  'resource',
      name:      resource.name,
      image:     resource.image,
      unitPrice: resource.price,
      quantity:  qty,
    ));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${resource.name} added to cart!',
          style: AppTheme.bodyText.copyWith(color: AppTheme.accentGold)),
      backgroundColor: AppTheme.surfaceCard,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: Column(
        children: [
          // Category filter
          _buildCategoryFilter(),

          // Content
          Expanded(
            child: _isLoading
                ? _buildShimmer()
                : _error != null
                    ? EmptyStateWidget(
                        icon: Icons.error_outline,
                        title: 'Oops!',
                        subtitle: _error!,
                        buttonLabel: 'Retry',
                        onButtonPressed: _loadResources,
                      )
                    : _resources.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.auto_awesome_outlined,
                            title: 'No Resources Found',
                            subtitle: 'Check back later for new galactic resources.',
                          )
                        : RefreshIndicator(
                            onRefresh: _loadResources,
                            color: AppTheme.accentGold,
                            child: GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.72,
                              ),
                              itemCount: _resources.length,
                              itemBuilder: (_, i) =>
                                  _ResourceCard(
                                    resource: _resources[i],
                                    onAddToCart: _addToCart,
                                  ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      color: AppTheme.primaryMid,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: _categories.map((cat) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CategoryChip(
              label: cat,
              isSelected: _selectedCategory == cat,
              onTap: () {
                setState(() => _selectedCategory = cat);
                _loadResources();
              },
            ),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => const ShimmerCard(),
    );
  }
}

class _ResourceCard extends StatefulWidget {
  final ResourceModel resource;
  final Function(ResourceModel, int) onAddToCart;

  const _ResourceCard({required this.resource, required this.onAddToCart});

  @override
  State<_ResourceCard> createState() => _ResourceCardState();
}

class _ResourceCardState extends State<_ResourceCard> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final price = NumberFormat.currency(symbol: '\$').format(widget.resource.price);
    final inCart = context.watch<CartProvider>()
        .containsItem(widget.resource.id, 'resource');

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: inCart
              ? AppTheme.accentGold.withOpacity(0.5)
              : AppTheme.surfaceDivider,
          width: inCart ? 1.5 : 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Expanded(
            flex: 3,
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                color: AppTheme.primaryLight,
              ),
              width: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.asset(
                  AppConstants.getResourceImage(widget.resource.name),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.auto_awesome,
                    color: AppTheme.accentGold,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),

          // Info
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category chip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.accentPurple.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      widget.resource.category,
                      style: AppTheme.captionText
                          .copyWith(color: AppTheme.accentPurple, fontSize: 10),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(widget.resource.name,
                      style: AppTheme.cardTitle.copyWith(fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const Spacer(),
                  Text(price, style: AppTheme.priceText.copyWith(fontSize: 14)),
                  Text('Stock: ${widget.resource.stock}',
                      style: AppTheme.captionText.copyWith(
                        color: widget.resource.stock > 0
                            ? AppTheme.successGreen
                            : AppTheme.errorRed,
                      )),
                  const SizedBox(height: 6),

                  // Qty stepper + add button
                  Row(
                    children: [
                      // Minus
                      _qtyBtn(Icons.remove, () {
                        if (_qty > 1) setState(() => _qty--);
                      }),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text('$_qty',
                            style: AppTheme.cardTitle
                                .copyWith(color: AppTheme.accentGold, fontSize: 13)),
                      ),
                      // Plus
                      _qtyBtn(Icons.add, () => setState(() => _qty++)),
                      const Spacer(),
                      // Add to cart
                      GestureDetector(
                        onTap: widget.resource.stock > 0
                            ? () => widget.onAddToCart(widget.resource, _qty)
                            : null,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            gradient: widget.resource.stock > 0
                                ? AppTheme.goldGradient
                                : null,
                            color: widget.resource.stock > 0
                                ? null
                                : AppTheme.surfaceDivider,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.add_shopping_cart_rounded,
                            color: widget.resource.stock > 0
                                ? AppTheme.primaryDark
                                : AppTheme.textSecondary,
                            size: 16,
                          ),
                        ),
                      ),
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

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.surfaceDivider),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 12, color: AppTheme.accentGold),
      ),
    );
  }
}