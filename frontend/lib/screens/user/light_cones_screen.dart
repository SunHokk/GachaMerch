import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/light_cone_model.dart';
import '../../models/cart_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/common_widgets.dart';
import 'package:intl/intl.dart';

class LightConesScreen extends StatefulWidget {
  const LightConesScreen({super.key});

  @override
  State<LightConesScreen> createState() => _LightConesScreenState();
}

class _LightConesScreenState extends State<LightConesScreen> {
  final ApiService _api = ApiService();
  List<LightConeModel> _cones = [];
  bool _isLoading = true;
  String? _error;
  int? _selectedStar;

  @override
  void initState() {
    super.initState();
    _loadCones();
  }

  Future<void> _loadCones() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final endpoint = _selectedStar == null
          ? AppConstants.lightConesEndpoint
          : '${AppConstants.lightConesEndpoint}?star_rating=$_selectedStar';
      final response = await _api.get(endpoint);
      final list = (response['data']['light_cones'] as List)
          .map((e) => LightConeModel.fromJson(e))
          .toList();
      setState(() { _cones = list; _isLoading = false; });
    } on ApiException catch (e) {
      setState(() { _error = e.message; _isLoading = false; });
    } catch (_) {
      setState(() { _error = 'Failed to load light cones.'; _isLoading = false; });
    }
  }

  void _addToCart(LightConeModel cone, int qty) {
    context.read<CartProvider>().addItem(CartItemModel(
      itemId:    cone.id,
      itemType:  'light_cone',
      name:      cone.name,
      image:     cone.fullImageUrl(AppConstants.baseUrl),
      unitPrice: cone.price,
      quantity:  qty,
    ));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${cone.name} added to cart!',
          style: AppTheme.bodyText.copyWith(color: AppTheme.accentGold)),
      backgroundColor: AppTheme.surfaceCard,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: Column(
        children: [
          _buildStarFilter(),
          Expanded(
            child: _isLoading
                ? _buildShimmer()
                : _error != null
                    ? EmptyStateWidget(
                        icon: Icons.error_outline,
                        title: 'Error',
                        subtitle: _error!,
                        buttonLabel: 'Retry',
                        onButtonPressed: _loadCones,
                      )
                    : _cones.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.shield_outlined,
                            title: 'No Light Cones Found',
                            subtitle: 'No light cones available in this category.',
                          )
                        : RefreshIndicator(
                            onRefresh: _loadCones,
                            color: AppTheme.accentGold,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _cones.length,
                              itemBuilder: (_, i) => _LightConeCard(
                                cone: _cones[i],
                                onAddToCart: _addToCart,
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildStarFilter() {
    return Container(
      color: AppTheme.primaryMid,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        children: [
          CategoryChip(
            label: 'All Stars',
            isSelected: _selectedStar == null,
            onTap: () { setState(() => _selectedStar = null); _loadCones(); },
          ),
          const SizedBox(width: 8),
          ...AppConstants.starRatings.map((star) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () { setState(() => _selectedStar = star); _loadCones(); },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedStar == star
                      ? AppTheme.starColor(star).withOpacity(0.15)
                      : AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedStar == star
                        ? AppTheme.starColor(star)
                        : AppTheme.surfaceDivider,
                    width: _selectedStar == star ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded,
                        color: AppTheme.starColor(star), size: 14),
                    const SizedBox(width: 4),
                    Text('$star★',
                        style: AppTheme.captionText.copyWith(
                          color: _selectedStar == star
                              ? AppTheme.starColor(star)
                              : AppTheme.textSecondary,
                          fontWeight: _selectedStar == star
                              ? FontWeight.w700
                              : FontWeight.w500,
                        )),
                  ],
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 120,
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _LightConeCard extends StatefulWidget {
  final LightConeModel cone;
  final Function(LightConeModel, int) onAddToCart;

  const _LightConeCard({required this.cone, required this.onAddToCart});

  @override
  State<_LightConeCard> createState() => _LightConeCardState();
}

class _LightConeCardState extends State<_LightConeCard> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final price = NumberFormat.currency(symbol: '\$').format(widget.cone.price);
    final starColor = AppTheme.starColor(widget.cone.starRating);
    final imageUrl = widget.cone.fullImageUrl(AppConstants.baseUrl);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: starColor.withOpacity(0.3),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: starColor.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
            child: Container(
              width: 100,
              height: 120,
              color: AppTheme.primaryLight,
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => const Center(
                  child: CircularProgressIndicator(
                      color: AppTheme.accentGold, strokeWidth: 2),
                ),
                errorWidget: (_, __, ___) => Icon(
                  Icons.shield_rounded,
                  color: starColor.withOpacity(0.5),
                  size: 40,
                ),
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
                  // Stars
                  StarRatingWidget(rating: widget.cone.starRating, size: 14),
                  const SizedBox(height: 4),
                  Text(widget.cone.name,
                      style: AppTheme.cardTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(widget.cone.description,
                      style: AppTheme.captionText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(price, style: AppTheme.priceText),
                      const Spacer(),
                      Text(
                        widget.cone.stock > 0
                            ? 'In Stock: ${widget.cone.stock}'
                            : 'Out of Stock',
                        style: AppTheme.captionText.copyWith(
                          color: widget.cone.stock > 0
                              ? AppTheme.successGreen
                              : AppTheme.errorRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      QuantityStepper(
                        quantity: _qty,
                        onIncrement: () => setState(() => _qty++),
                        onDecrement: () {
                          if (_qty > 1) setState(() => _qty--);
                        },
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: widget.cone.stock > 0
                            ? () => widget.onAddToCart(widget.cone, _qty)
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: widget.cone.stock > 0
                                ? AppTheme.goldGradient
                                : null,
                            color: widget.cone.stock > 0
                                ? null
                                : AppTheme.surfaceDivider,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_shopping_cart_rounded,
                                  color: widget.cone.stock > 0
                                      ? AppTheme.primaryDark
                                      : AppTheme.textSecondary,
                                  size: 14),
                              const SizedBox(width: 4),
                              Text(
                                'Add',
                                style: AppTheme.captionText.copyWith(
                                  color: widget.cone.stock > 0
                                      ? AppTheme.primaryDark
                                      : AppTheme.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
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
}