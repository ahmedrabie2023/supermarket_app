import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product.dart';
import '../../services/db.dart';
import '../../widgets/product_image.dart';

class ProductForm extends StatefulWidget {
  final Product? product;
  const ProductForm({super.key, this.product});
  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  late final _name = TextEditingController(text: widget.product?.name);
  late final _desc = TextEditingController(text: widget.product?.description);
  late final _price = TextEditingController(text: widget.product?.price.toString());
  late final _stock = TextEditingController(text: widget.product?.stock.toString());
  late String _image = widget.product?.imageUrl ?? '';
  late bool _active = widget.product?.active ?? true;
  late String? _category = widget.product?.category;
  bool _busy = false;

  void _err(Object e) {
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حصل خطأ: $e'), duration: const Duration(seconds: 8)));
  }

  Future<void> _pick() async {
    try {
      final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 400, imageQuality: 50);
      if (x == null) return;
      setState(() => _busy = true);
      final Uint8List bytes = await x.readAsBytes();
      _image = await Db.uploadImage(bytes, x.name);
      if (mounted) setState(() => _busy = false);
    } catch (e) {
      _err(e);
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _category == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب الاسم واختار القسم')));
      return;
    }
    setState(() => _busy = true);
    try {
      final p = Product(
        id: widget.product?.id ?? '',
        name: _name.text.trim(),
        category: _category!,
        description: _desc.text.trim(),
        imageUrl: _image,
        price: double.tryParse(_price.text) ?? 0,
        stock: int.tryParse(_stock.text) ?? 0,
        active: _active,
      );
      await Db.saveProduct(p, isNew: widget.product == null);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _err(e);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.product == null ? 'منتج جديد' : 'تعديل المنتج')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          GestureDetector(
            onTap: _busy ? null : _pick,
            child: Container(
              height: 180,
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(12)),
              child: _image.isEmpty
                  ? const Center(child: Icon(Icons.add_a_photo, size: 40))
                  : ClipRRect(borderRadius: BorderRadius.circular(12), child: ProductImage(_image, width: double.infinity)),
            ),
          ),
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'اسم المنتج')),
          TextField(controller: _desc, maxLines: 2, decoration: const InputDecoration(labelText: 'الوصف')),
          TextField(controller: _price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعر (ج.م)')),
          TextField(controller: _stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية المتاحة')),
          StreamBuilder<List<String>>(
            stream: Db.categories(),
            builder: (_, s) => DropdownButtonFormField<String>(
              value: (s.data ?? <String>[]).contains(_category) ? _category : null,
              decoration: const InputDecoration(labelText: 'القسم'),
              items: [for (final c in s.data ?? <String>[]) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => setState(() => _category = v),
            ),
          ),
          SwitchListTile(title: const Text('ظاهر للعملاء'), value: _active, onChanged: (v) => setState(() => _active = v)),
          const SizedBox(height: 12),
          FilledButton(onPressed: _busy ? null : _save, child: _busy ? const CircularProgressIndicator() : const Text('حفظ')),
        ]),
      );
}
