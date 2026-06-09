import 'package:flutter/material.dart';
import '../../models/resource_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/common_widgets.dart';
import 'package:intl/intl.dart';

class AdminResourcesScreen extends StatefulWidget {
  const AdminResourcesScreen({super.key});

  @override
  State<AdminResourcesScreen> createState() => _AdminResourcesScreenState();
}

class _AdminResourcesScreenState extends State<AdminResourcesScreen> {
  final ApiService _api = ApiService();
  List<ResourceModel> _resources = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadResources();
  }

  Future<void> _loadResources() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final response = await _api.get(AppConstants.resourcesEndpoint);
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

  Future<void> _deleteResource(ResourceModel resource) async {
    final confirmed = await _showDeleteConfirm(resource.name);
    if (!confirmed) return;
    try {
      await _api.delete('${AppConstants.resourcesEndpoint}/${resource.id}');
      _showSnack('${resource.name} removed from store.', isError: false);
      _loadResources();
    } on ApiException catch (e) {
      _showSnack(e.message, isError: true);
    } catch (_) {
      _showSnack('Failed to delete resource.', isError: true);
    }
  }

  Future<bool> _showDeleteConfirm(String name) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: AppTheme.surfaceCard,
            title: const Text('Remove Resource', style: AppTheme.pageTitle),
            content: Text(
              'Are you sure you want to remove "$name" from the store?',
              style: AppTheme.bodyText,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Cancel',
                    style: AppTheme.bodyText.copyWith(color: AppTheme.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('Remove',
                    style: AppTheme.bodyText.copyWith(color: AppTheme.errorRed)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
          style: AppTheme.bodyText.copyWith(
              color: isError ? AppTheme.errorRed : AppTheme.successGreen)),
      backgroundColor: AppTheme.surfaceCard,
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.primaryMid,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddResourceSheet(onSaved: _loadResources),
    );
  }

  void _openEditSheet(ResourceModel resource) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.primaryMid,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditResourceSheet(
        resource: resource,
        onSaved: _loadResources,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentGold))
          : _error != null
              ? EmptyStateWidget(
                  icon: Icons.error_outline,
                  title: 'Error',
                  subtitle: _error!,
                  buttonLabel: 'Retry',
                  onButtonPressed: _loadResources,
                )
              : Stack(
                  children: [
                    _resources.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.auto_awesome_outlined,
                            title: 'No Resources',
                            subtitle: 'Tap + to add your first resource.',
                          )
                        : RefreshIndicator(
                            onRefresh: _loadResources,
                            color: AppTheme.accentGold,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                              itemCount: _resources.length,
                              itemBuilder: (_, i) => _AdminResourceCard(
                                resource: _resources[i],
                                onEdit: () => _openEditSheet(_resources[i]),
                                onDelete: () => _deleteResource(_resources[i]),
                              ),
                            ),
                          ),

                    // FAB
                    Positioned(
                      bottom: 20,
                      right: 20,
                      child: FloatingActionButton.extended(
                        onPressed: _openAddSheet,
                        backgroundColor: AppTheme.accentGold,
                        icon: const Icon(Icons.add, color: AppTheme.primaryDark),
                        label: Text('Add Resource', style: AppTheme.buttonText),
                      ),
                    ),
                  ],
                ),
    );
  }
}

// ── Resource card for admin list ───────────────────────────────────────────
class _AdminResourceCard extends StatelessWidget {
  final ResourceModel resource;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminResourceCard({
    required this.resource,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final price = NumberFormat.currency(symbol: '\$').format(resource.price);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.surfaceDivider, width: 0.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 52,
            height: 52,
            color: AppTheme.primaryLight,
            child: Image.asset(
              AppConstants.getResourceImage(resource.name),
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.auto_awesome, color: AppTheme.accentGold),
            ),
          ),
        ),
        title: Text(resource.name, style: AppTheme.cardTitle),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(resource.category, style: AppTheme.captionText),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(price, style: AppTheme.priceText.copyWith(fontSize: 13)),
                const SizedBox(width: 12),
                Text('Stock: ${resource.stock}',
                    style: AppTheme.captionText.copyWith(
                      color: resource.stock > 0
                          ? AppTheme.successGreen
                          : AppTheme.errorRed,
                    )),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_rounded,
                  color: AppTheme.accentBlue, size: 20),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded,
                  color: AppTheme.errorRed, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Add Resource Bottom Sheet ──────────────────────────────────────────────
class _AddResourceSheet extends StatefulWidget {
  final VoidCallback onSaved;
  const _AddResourceSheet({required this.onSaved});

  @override
  State<_AddResourceSheet> createState() => _AddResourceSheetState();
}

class _AddResourceSheetState extends State<_AddResourceSheet> {
  final _formKey  = GlobalKey<FormState>();
  final _stockCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final ApiService _api = ApiService();

  String? _selectedCategory;
  String? _selectedName;
  bool _isLoading = false;
  String? _error;

  List<String> get _namesForCategory =>
      _selectedCategory == null
          ? []
          : AppConstants.resourceNames[_selectedCategory!] ?? [];

  @override
  void dispose() {
    _stockCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      setState(() => _error = 'Please select a category.');
      return;
    }
    if (_selectedName == null) {
      setState(() => _error = 'Please select a resource name.');
      return;
    }
    setState(() { _isLoading = true; _error = null; });
    try {
      await _api.post(AppConstants.resourcesEndpoint, {
        'name':     _selectedName,
        'category': _selectedCategory,
        'stock':    int.parse(_stockCtrl.text.trim()),
        'price':    double.parse(_priceCtrl.text.trim()),
      });
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      setState(() { _error = e.message; _isLoading = false; });
    } catch (_) {
      setState(() { _error = 'Failed to add resource.'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20, right: 20, top: 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(
                title: 'ADD RESOURCE',
                subtitle: 'Add a new galactic resource to the store',
              ),
              const SizedBox(height: 24),

              if (_error != null) ...[
                ErrorMessageBox(message: _error!),
                const SizedBox(height: 16),
              ],

              // Category dropdown
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                dropdownColor: AppTheme.primaryMid,
                style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
                items: AppConstants.resourceCategories
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        ))
                    .toList(),
                onChanged: (val) => setState(() {
                  _selectedCategory = val;
                  _selectedName = null;
                }),
                validator: (val) =>
                    val == null ? 'Please select a category.' : null,
              ),
              const SizedBox(height: 16),

              // Name dropdown (depends on category)
              DropdownButtonFormField<String>(
                value: _selectedName,
                decoration: const InputDecoration(labelText: 'Resource Name'),
                dropdownColor: AppTheme.primaryMid,
                style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
                items: _namesForCategory
                    .map((name) => DropdownMenuItem(
                          value: name,
                          child: Text(name),
                        ))
                    .toList(),
                onChanged: _selectedCategory == null
                    ? null
                    : (val) => setState(() => _selectedName = val),
                validator: (val) =>
                    val == null ? 'Please select a resource name.' : null,
              ),
              const SizedBox(height: 16),

              // Stock
              TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Stock Quantity',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: Validators.validateStock,
              ),
              const SizedBox(height: 16),

              // Price
              TextFormField(
                controller: _priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Price (USD)',
                  prefixIcon: Icon(Icons.attach_money_rounded),
                ),
                validator: Validators.validatePrice,
              ),
              const SizedBox(height: 28),

              GoldButton(
                label: 'ADD TO STORE',
                onPressed: _isLoading ? null : _submit,
                isLoading: _isLoading,
                icon: Icons.add_circle_outline_rounded,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Edit Resource Bottom Sheet ─────────────────────────────────────────────
class _EditResourceSheet extends StatefulWidget {
  final ResourceModel resource;
  final VoidCallback onSaved;

  const _EditResourceSheet({required this.resource, required this.onSaved});

  @override
  State<_EditResourceSheet> createState() => _EditResourceSheetState();
}

class _EditResourceSheetState extends State<_EditResourceSheet> {
  late final TextEditingController _stockCtrl;
  late final TextEditingController _priceCtrl;
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _stockCtrl = TextEditingController(text: '${widget.resource.stock}');
    _priceCtrl =
        TextEditingController(text: widget.resource.price.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _stockCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; _error = null; });
    try {
      await _api.put(
        '${AppConstants.resourcesEndpoint}/${widget.resource.id}',
        {
          'stock': int.parse(_stockCtrl.text.trim()),
          'price': double.parse(_priceCtrl.text.trim()),
        },
      );
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      setState(() { _error = e.message; _isLoading = false; });
    } catch (_) {
      setState(() { _error = 'Failed to update resource.'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20, right: 20, top: 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDivider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'EDIT RESOURCE',
              subtitle: widget.resource.name,
            ),
            const SizedBox(height: 24),

            if (_error != null) ...[
              ErrorMessageBox(message: _error!),
              const SizedBox(height: 16),
            ],

            TextFormField(
              controller: _stockCtrl,
              keyboardType: TextInputType.number,
              style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Stock Quantity',
                prefixIcon: Icon(Icons.inventory_2_outlined),
              ),
              validator: Validators.validateStock,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Price (USD)',
                prefixIcon: Icon(Icons.attach_money_rounded),
              ),
              validator: Validators.validatePrice,
            ),
            const SizedBox(height: 28),

            GoldButton(
              label: 'SAVE CHANGES',
              onPressed: _isLoading ? null : _submit,
              isLoading: _isLoading,
              icon: Icons.save_rounded,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}