import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/common_widgets.dart';
import 'package:intl/intl.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final ApiService _api = ApiService();
  List<OrderModel> _orders = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final response = await _api.get(AppConstants.ordersEndpoint);
      final list = (response['data']['orders'] as List)
          .map((e) => OrderModel.fromJson(e))
          .toList();
      setState(() { _orders = list; _isLoading = false; });
    } on ApiException catch (e) {
      setState(() { _error = e.message; _isLoading = false; });
    } catch (_) {
      setState(() { _error = 'Failed to load orders.'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentGold))
          : _error != null
              ? EmptyStateWidget(
                  icon: Icons.error_outline,
                  title: 'Error',
                  subtitle: _error!,
                  buttonLabel: 'Retry',
                  onButtonPressed: _loadOrders,
                )
              : _orders.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.receipt_long_outlined,
                      title: 'No Orders Yet',
                      subtitle: 'Your purchase history will appear here.',
                    )
                  : RefreshIndicator(
                      onRefresh: _loadOrders,
                      color: AppTheme.accentGold,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _orders.length,
                        itemBuilder: (_, i) => _OrderCard(order: _orders[i]),
                      ),
                    ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final total   = NumberFormat.currency(symbol: '\$').format(order.totalAmount);
    final date    = DateFormat('MMM d, yyyy · h:mm a').format(order.createdAt);
    final shortId = order.id.substring(0, 8).toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.surfaceDivider, width: 0.5),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        iconColor: AppTheme.accentGold,
        collapsedIconColor: AppTheme.textSecondary,
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order #$shortId', style: AppTheme.cardTitle),
                  const SizedBox(height: 4),
                  Text(date, style: AppTheme.captionText),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(total, style: AppTheme.priceText),
                const SizedBox(height: 4),
                _StatusBadge(status: order.status),
              ],
            ),
          ],
        ),
        children: order.items.map((item) => _OrderItemRow(item: item)).toList(),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'completed': color = AppTheme.successGreen; break;
      case 'cancelled': color = AppTheme.errorRed; break;
      default:          color = AppTheme.accentGold;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTheme.captionText.copyWith(color: color, fontSize: 10),
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  final OrderItemModel item;
  const _OrderItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final subtotal = NumberFormat.currency(symbol: '\$').format(item.subtotal);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: AppTheme.accentGold,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(item.itemName,
                style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary)),
          ),
          Text('×${item.quantity}  $subtotal',
              style: AppTheme.captionText.copyWith(color: AppTheme.accentGold)),
        ],
      ),
    );
  }
}