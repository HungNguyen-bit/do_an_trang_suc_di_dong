import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VoucherAdminScreen extends StatefulWidget {
  const VoucherAdminScreen({Key? key}) : super(key: key);

  @override
  State<VoucherAdminScreen> createState() => _VoucherAdminScreenState();
}

class _VoucherAdminScreenState extends State<VoucherAdminScreen> {
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
  final _formKey = GlobalKey<FormState>();
  String? _editingId;
  String _code = '';
  String _type = 'fixed';
  double _value = 0;
  double _minOrderAmount = 0;
  bool _isLoading = false;
  DateTime? _startDate;
  DateTime? _endDate;

  Future<void> _showVoucherDialog({DocumentSnapshot? doc}) async {
    if (doc != null) {
      _editingId = doc.id;
      _code = doc['code'] ?? '';
      _type = doc['type'] ?? 'fixed';
      _value = (doc['value'] as num?)?.toDouble() ?? 0;
      _minOrderAmount = (doc['minOrderAmount'] as num?)?.toDouble() ?? 0;
      _startDate = (doc['startDate'] != null && doc['startDate'] is Timestamp)
          ? (doc['startDate'] as Timestamp).toDate()
          : null;
      _endDate = (doc['endDate'] != null && doc['endDate'] is Timestamp)
          ? (doc['endDate'] as Timestamp).toDate()
          : null;
    } else {
      _editingId = null;
      _code = '';
      _type = 'fixed';
      _value = 0;
      _minOrderAmount = 0;
      _startDate = null;
      _endDate = null;
    }
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_editingId == null ? 'Thêm mã giảm giá' : 'Sửa mã giảm giá'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: _code,
                  decoration: const InputDecoration(labelText: 'Mã giảm giá'),
                  validator: (v) => v == null || v.isEmpty ? 'Không được để trống' : null,
                  onChanged: (v) => _code = v.trim(),
                ),
                DropdownButtonFormField<String>(
                  value: _type,
                  items: const [
                    DropdownMenuItem(value: 'fixed', child: Text('Giảm số tiền cố định')),
                    DropdownMenuItem(value: 'percent', child: Text('Giảm theo %')),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? 'fixed'),
                  decoration: const InputDecoration(labelText: 'Loại giảm giá'),
                ),
                TextFormField(
                  initialValue: _value.toString(),
                  decoration: const InputDecoration(labelText: 'Giá trị giảm'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || double.tryParse(v) == null ? 'Nhập số hợp lệ' : null,
                  onChanged: (v) => _value = double.tryParse(v) ?? 0,
                ),
                TextFormField(
                  initialValue: _minOrderAmount.toString(),
                  decoration: const InputDecoration(labelText: 'Đơn tối thiểu'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || double.tryParse(v) == null ? 'Nhập số hợp lệ' : null,
                  onChanged: (v) => _minOrderAmount = double.tryParse(v) ?? 0,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InputDatePickerFormField(
                        initialDate: _startDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        fieldLabelText: 'Ngày bắt đầu',
                        onDateSubmitted: (date) => _startDate = date,
                        onDateSaved: (date) => _startDate = date,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InputDatePickerFormField(
                        initialDate: _endDate ?? DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        fieldLabelText: 'Ngày hết hạn',
                        onDateSubmitted: (date) => _endDate = date,
                        onDateSaved: (date) => _endDate = date,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: _isLoading
                ? null
                : () async {
                    if (!_formKey.currentState!.validate()) return;
                    setState(() => _isLoading = true);
                    final data = {
                      'code': _code,
                      'type': _type,
                      'value': _value,
                      'minOrderAmount': _minOrderAmount,
                      'startDate': _startDate != null ? Timestamp.fromDate(_startDate!) : null,
                      'endDate': _endDate != null ? Timestamp.fromDate(_endDate!) : null,
                    };
                    final ref = FirebaseFirestore.instance.collection('vouchers');
                    if (_editingId == null) {
                      await ref.add(data);
                    } else {
                      await ref.doc(_editingId).update(data);
                    }
                    setState(() => _isLoading = false);
                    Navigator.pop(context);
                  },
            child: Text(_editingId == null ? 'Thêm' : 'Cập nhật'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteVoucher(String id) async {
    await FirebaseFirestore.instance.collection('vouchers').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý mã giảm giá')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showVoucherDialog(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('vouchers').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('Chưa có mã giảm giá nào.'));
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, i) {
              final doc = docs[i];
              final startDate = (doc['startDate'] != null && doc['startDate'] is Timestamp)
                  ? (doc['startDate'] as Timestamp).toDate()
                  : null;
              final endDate = (doc['endDate'] != null && doc['endDate'] is Timestamp)
                  ? (doc['endDate'] as Timestamp).toDate()
                  : null;
              return ListTile(
                title: Text('${doc['code']} - ${doc['type'] == 'fixed' ? '${doc['value']}đ' : '${doc['value']}%'}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Đơn tối thiểu: ${doc['minOrderAmount']}đ'),
                    if (startDate != null && endDate != null)
                      Text('Hiệu lực: ${_formatDate(startDate)} - ${_formatDate(endDate)}'),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showVoucherDialog(doc: doc),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteVoucher(doc.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

}
