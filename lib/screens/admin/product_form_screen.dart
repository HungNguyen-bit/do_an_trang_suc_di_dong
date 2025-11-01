import 'package:flutter/material.dart';
import 'package:di_dong_trang_suc/models/product.dart';
import 'package:di_dong_trang_suc/services/firestore_service.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameCtrl.text = widget.product!.name;
      _descCtrl.text = widget.product!.description;
      _categoryCtrl.text = widget.product!.categoryId;
      _priceCtrl.text = widget.product!.basePrice.toString();
      _stockCtrl.text = widget.product!.stockQuantity.toString();
      _imageCtrl.text = widget.product!.imageUrls.isNotEmpty
          ? widget.product!.imageUrls.first
          : '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _categoryCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final product = Product(
      id: widget.product?.id ?? '',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      categoryId: _categoryCtrl.text.trim(),
      basePrice: double.tryParse(_priceCtrl.text.trim()) ?? 0.0,
      stockQuantity: int.tryParse(_stockCtrl.text.trim()) ?? 0,
      imageUrls: _imageCtrl.text.trim().isEmpty ? [] : [_imageCtrl.text.trim()],
    );

    final service = FirestoreService();

    try {
      if (widget.product == null) {
        await service.addProduct(product);
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã thêm sản phẩm mới')));
      } else {
        await service.updateProduct(product);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật sản phẩm thành công')),
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop(); // quay về list
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi khi lưu sản phẩm: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Sửa sản phẩm' : 'Thêm sản phẩm'),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Tên
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên sản phẩm'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập tên'
                    : null,
              ),
              const SizedBox(height: 12),

              // Mô tả (required)
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập mô tả'
                    : null,
                maxLines: 3,
              ),
              const SizedBox(height: 12),

              // categoryId (required)
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(labelText: 'Mã/ID danh mục'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập categoryId'
                    : null,
              ),
              const SizedBox(height: 12),

              // Giá
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: 'Giá (VNĐ)'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập giá'
                    : null,
              ),
              const SizedBox(height: 12),

              // Tồn kho
              TextFormField(
                controller: _stockCtrl,
                decoration: const InputDecoration(labelText: 'Tồn kho'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập số lượng tồn'
                    : null,
              ),
              const SizedBox(height: 12),

              // Image URL (optional)
              TextFormField(
                controller: _imageCtrl,
                decoration: const InputDecoration(
                  labelText: 'URL hình ảnh (tùy chọn)',
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _saving ? null : _saveProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(isEdit ? 'Cập nhật' : 'Thêm mới'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
