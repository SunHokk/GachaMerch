import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/light_cone_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/common_widgets.dart';
import 'package:intl/intl.dart';

class AdminLightConesScreen extends StatefulWidget {
  const AdminLightConesScreen({super.key});

  @override
  State<AdminLightConesScreen> createState() => _AdminLightConesScreenState();
}

class _AdminLightConesScreenState extends State<AdminLightConesScreen> {
  final ApiService _api = ApiService();
  List<LightConeModel> _cones = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCones();
  }

  Future<void> _loadCones() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _api.get(AppConstants.lightConesEndpoint);
      final list = (response['data']['light_cones'] as List)
          .map((e) => LightConeModel.fromJson(e))
          .toList();
      setState(() {
        _cones = list;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Failed to load light cones.';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteCone(LightConeModel cone) async {
    final confirmed = await _showDeleteConfirm(cone.name);
    if (!confirmed) return;
    try {
      await _api.delete('${AppConstants.lightConesEndpoint}/${cone.id}');
      _showSnack('"${cone.name}" removed from store.', isError: false);
      _loadCones();
    } on ApiException catch (e) {
      _showSnack(e.message, isError: true);
    } catch (_) {
      _showSnack('Failed to delete light cone.', isError: true);
    }
  }

  Future<bool> _showDeleteConfirm(String name) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: AppTheme.surfaceCard,
            title: const Text('Remove Light Cone', style: AppTheme.pageTitle),
            content: Text(
              'Are you sure you want to remove "$name" from the store?',
              style: AppTheme.bodyText,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Cancel',
                    style:
                        AppTheme.bodyText.copyWith(color: AppTheme.textSecondary)),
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
      builder: (_) => _AddLightConeSheet(onSaved: _loadCones),
    );
  }

  void _openEditSheet(LightConeModel cone) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.primaryMid,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditLightConeSheet(cone: cone, onSaved: _loadCones),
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
                  onButtonPressed: _loadCones,
                )
              : Stack(
                  children: [
                    _cones.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.shield_outlined,
                            title: 'No Light Cones',
                            subtitle: 'Tap + to add your first light cone.',
                          )
                        : RefreshIndicator(
                            onRefresh: _loadCones,
                            color: AppTheme.accentGold,
                            child: ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 16, 16, 90),
                              itemCount: _cones.length,
                              itemBuilder: (_, i) => _AdminLightConeCard(
                                cone: _cones[i],
                                onEdit: () => _openEditSheet(_cones[i]),
                                onDelete: () => _deleteCone(_cones[i]),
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
                        label: Text('Add Light Cone', style: AppTheme.buttonText),
                      ),
                    ),
                  ],
                ),
    );
  }
}

// ── Admin list card ────────────────────────────────────────────────────────
class _AdminLightConeCard extends StatelessWidget {
  final LightConeModel cone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminLightConeCard({
    required this.cone,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final price = NumberFormat.currency(symbol: '\$').format(cone.price);
    final starColor = AppTheme.starColor(cone.starRating);
    final imageUrl = cone.fullImageUrl(AppConstants.baseUrl);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: starColor.withOpacity(0.3), width: 0.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 52,
            height: 52,
            color: AppTheme.primaryLight,
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Icon(
                Icons.shield_rounded,
                color: starColor.withOpacity(0.5),
                size: 28,
              ),
            ),
          ),
        ),
        title: Text(cone.name, style: AppTheme.cardTitle),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            StarRatingWidget(rating: cone.starRating, size: 13),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(price, style: AppTheme.priceText.copyWith(fontSize: 13)),
                const SizedBox(width: 12),
                Text(
                  'Stock: ${cone.stock}',
                  style: AppTheme.captionText.copyWith(
                    color: cone.stock > 0
                        ? AppTheme.successGreen
                        : AppTheme.errorRed,
                  ),
                ),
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

// ── Add Light Cone Bottom Sheet ────────────────────────────────────────────
class _AddLightConeSheet extends StatefulWidget {
  final VoidCallback onSaved;
  const _AddLightConeSheet({required this.onSaved});

  @override
  State<_AddLightConeSheet> createState() => _AddLightConeSheetState();
}

class _AddLightConeSheetState extends State<_AddLightConeSheet> {
  final _formKey      = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _descCtrl     = TextEditingController();
  final _priceCtrl    = TextEditingController();
  final ApiService _api = ApiService();
  final ImagePicker _picker = ImagePicker();

  int? _selectedStar;
  File? _imageFile;
  bool _isLoading = false;
  String? _error;
  String? _imageError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
        _imageError = null;
      });
    }
  }

  Future<void> _submit() async {
    // Validate star rating manually
    final starError = Validators.validateStarRating(_selectedStar);
    if (starError != null) {
      setState(() => _error = starError);
      return;
    }
    // Validate image
    final imgError = Validators.validateImage(_imageFile?.path);
    if (imgError != null) {
      setState(() => _imageError = imgError);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _imageError = null;
    });

    try {
      await _api.postMultipart(
        AppConstants.lightConesEndpoint,
        {
          'name':        _nameCtrl.text.trim(),
          'star_rating': '$_selectedStar',
          'description': _descCtrl.text.trim(),
          'price':       _priceCtrl.text.trim(),
        },
        _imageFile,
      );
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Failed to add light cone.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const SectionHeader(
                title: 'ADD LIGHT CONE',
                subtitle: 'Add a new light cone to the store',
              ),
              const SizedBox(height: 24),

              // Error box
              if (_error != null) ...[
                ErrorMessageBox(message: _error!),
                const SizedBox(height: 16),
              ],

              // Star rating selector
              Text('Star Rating', style: AppTheme.bodyText),
              const SizedBox(height: 8),
              Row(
                children: AppConstants.starRatings.map((star) {
                  final isSelected = _selectedStar == star;
                  final color = AppTheme.starColor(star);
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _selectedStar = star),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withOpacity(0.15)
                              : AppTheme.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? color
                                : AppTheme.surfaceDivider,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star_rounded,
                                color: color, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '$star★',
                              style: AppTheme.bodyText.copyWith(
                                color: isSelected
                                    ? color
                                    : AppTheme.textSecondary,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Name
              TextFormField(
                controller: _nameCtrl,
                style:
                    AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Light Cone Name',
                  prefixIcon: Icon(Icons.shield_outlined),
                ),
                validator: Validators.validateLightConeName,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                style:
                    AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 48),
                    child: Icon(Icons.description_outlined),
                  ),
                ),
                validator: Validators.validateDescription,
              ),
              const SizedBox(height: 16),

              // Price
              TextFormField(
                controller: _priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style:
                    AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Price (USD)',
                  prefixIcon: Icon(Icons.attach_money_rounded),
                ),
                validator: Validators.validatePrice,
              ),
              const SizedBox(height: 16),

              // Image picker
              Text('Light Cone Image', style: AppTheme.bodyText),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _imageError != null
                          ? AppTheme.errorRed
                          : AppTheme.surfaceDivider,
                    ),
                  ),
                  child: _imageFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _imageFile!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                color: AppTheme.accentGold.withOpacity(0.6),
                                size: 40),
                            const SizedBox(height: 8),
                            Text('Tap to select image',
                                style: AppTheme.captionText),
                          ],
                        ),
                ),
              ),
              if (_imageError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _imageError!,
                  style: AppTheme.captionText
                      .copyWith(color: AppTheme.errorRed),
                ),
              ],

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

// ── Edit Light Cone Bottom Sheet ───────────────────────────────────────────
class _EditLightConeSheet extends StatefulWidget {
  final LightConeModel cone;
  final VoidCallback onSaved;

  const _EditLightConeSheet({required this.cone, required this.onSaved});

  @override
  State<_EditLightConeSheet> createState() => _EditLightConeSheetState();
}

class _EditLightConeSheetState extends State<_EditLightConeSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();
  final ImagePicker _picker = ImagePicker();

  File? _newImageFile;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameCtrl  = TextEditingController(text: widget.cone.name);
    _descCtrl  = TextEditingController(text: widget.cone.description);
    _priceCtrl = TextEditingController(
        text: widget.cone.price.toStringAsFixed(2));
    _stockCtrl = TextEditingController(text: '${widget.cone.stock}');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (picked != null) {
      setState(() => _newImageFile = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await _api.putMultipart(
        '${AppConstants.lightConesEndpoint}/${widget.cone.id}',
        {
          'name':        _nameCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'price':       _priceCtrl.text.trim(),
          'stock':       _stockCtrl.text.trim(),
        },
        _newImageFile,
      );
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Failed to update light cone.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentImageUrl =
        widget.cone.fullImageUrl(AppConstants.baseUrl);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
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
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SectionHeader(
                title: 'EDIT LIGHT CONE',
                subtitle: widget.cone.name,
              ),
              const SizedBox(height: 24),

              if (_error != null) ...[
                ErrorMessageBox(message: _error!),
                const SizedBox(height: 16),
              ],

              // Name
              TextFormField(
                controller: _nameCtrl,
                style: AppTheme.bodyText
                    .copyWith(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Light Cone Name',
                  prefixIcon: Icon(Icons.shield_outlined),
                ),
                validator: Validators.validateLightConeName,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                style: AppTheme.bodyText
                    .copyWith(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                ),
                validator: Validators.validateDescription,
              ),
              const SizedBox(height: 16),

              // Price
              TextFormField(
                controller: _priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true),
                style: AppTheme.bodyText
                    .copyWith(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Price (USD)',
                  prefixIcon: Icon(Icons.attach_money_rounded),
                ),
                validator: Validators.validatePrice,
              ),
              const SizedBox(height: 16),

              // Stock
              TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                style: AppTheme.bodyText
                    .copyWith(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Stock',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: Validators.validateStock,
              ),
              const SizedBox(height: 16),

              // Image — shows current, tap to replace
              Text('Light Cone Image', style: AppTheme.bodyText),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.surfaceDivider),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _newImageFile != null
                            ? Image.file(_newImageFile!, fit: BoxFit.cover)
                            : CachedNetworkImage(
                                imageUrl: currentImageUrl,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => const Icon(
                                  Icons.shield_rounded,
                                  color: AppTheme.accentGold,
                                  size: 40,
                                ),
                              ),
                        // Overlay hint
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            color: Colors.black54,
                            child: Text(
                              'Tap to change image',
                              style: AppTheme.captionText,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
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
      ),
    );
  }
}