// lib/screens/add_edit_resource_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/resource_provider.dart';

class AddEditResourceScreen extends StatefulWidget {
  final ResourceModel? resource;
  const AddEditResourceScreen({super.key, this.resource});

  @override
  State<AddEditResourceScreen> createState() => _AddEditResourceScreenState();
}

class _AddEditResourceScreenState extends State<AddEditResourceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _stock = TextEditingController();
  final _image = TextEditingController();
  final _price = TextEditingController();
  String _type = 'character';
  bool _saving = false;

  bool get isEditMode => widget.resource != null;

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
    if (isEditMode) {
      _name.text = widget.resource!.name;
      _desc.text = widget.resource!.description ?? '';
      _stock.text = widget.resource!.stock.toString();
      _image.text = widget.resource!.image ?? '';
      _price.text = widget.resource!.price.toStringAsFixed(2);
      _type = widget.resource!.type;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _stock.dispose();
    _image.dispose();
    _price.dispose();
    super.dispose();
  }

  // Validasi stok tidak negatif
  String? _validateStock(String? v) {
    if (v == null || v.isEmpty) return 'Stok wajib diisi.';
    final n = int.tryParse(v);
    if (n == null) return 'Stok harus berupa bilangan bulat.';
    if (n < 0) return 'Stok tidak boleh negatif.';
    return null;
  }

  // Validasi harga tidak negatif
  String? _validatePrice(String? v) {
    if (v == null || v.isEmpty) return 'Harga wajib diisi.';
    final n = double.tryParse(v);
    if (n == null) return 'Harga harus berupa angka.';
    if (n < 0) return 'Harga tidak boleh negatif.';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final data = {
      'name': _name.text.trim(),
      'type': _type,
      'description': _desc.text.trim().isEmpty ? null : _desc.text.trim(),
      'stock': int.parse(_stock.text),
      'image': _image.text.trim().isEmpty ? null : _image.text.trim(),
      'price': double.parse(_price.text),
    };

    final provider = context.read<ResourceProvider>();
    final ok = isEditMode
        ? await provider.updateResource(widget.resource!.id, data)
        : await provider.createResource(data);

    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditMode ? '✅ Resource diperbarui!' : '✅ Resource dibuat!',
          ),
          backgroundColor: const Color(0xFF2ECC71),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Gagal menyimpan.'),
          backgroundColor: const Color(0xFFFF6B6B),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Resource' : 'Tambah Resource'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nama
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nama Resource *',
                  prefixIcon: Icon(Icons.label_outline),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi.' : null,
              ),
              const SizedBox(height: 16),

              // Tipe
              Text(
                'TIPE',
                style: TextStyle(
                  color: colors.secondary,
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _type,
                onChanged: (v) => setState(() => _type = v!),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                dropdownColor: const Color(0xFF141829),
                style: const TextStyle(
                  color: Color(0xFFE8EAFF),
                  fontFamily: 'Rajdhani',
                  fontSize: 16,
                ),
                items: _types
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t[0].toUpperCase() + t.substring(1)),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),

              // Deskripsi
              TextFormField(
                controller: _desc,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  prefixIcon: Icon(Icons.notes_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),

              // Stok
              TextFormField(
                controller: _stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok *',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: _validateStock,
              ),
              const SizedBox(height: 16),

              // Harga
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Harga (USD) *',
                  prefixIcon: Icon(Icons.attach_money_outlined),
                ),
                validator: _validatePrice,
              ),
              const SizedBox(height: 16),

              // URL Gambar
              TextFormField(
                controller: _image,
                decoration: const InputDecoration(
                  labelText: 'URL Gambar (opsional)',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditMode ? 'UPDATE RESOURCE' : 'BUAT RESOURCE'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
