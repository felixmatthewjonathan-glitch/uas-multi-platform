import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../models/asset_model.dart';
import '../services/api_service.dart';

class FormScreen extends StatefulWidget {
  final AssetModel? asset; // Jika null berarti tambah, jika ada berarti update

  FormScreen({this.asset});

  @override
  _FormScreenState createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _namaAsetCtrl;
  late TextEditingController _spesifikasiCtrl;
  late TextEditingController _tahunBeliCtrl;
  
  List<TypeModel> _types = [];
  int? _selectedTypeId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _namaAsetCtrl = TextEditingController(text: widget.asset?.namaAset ?? '');
    _spesifikasiCtrl = TextEditingController(text: widget.asset?.spesifikasi ?? '');
    _tahunBeliCtrl = TextEditingController(text: widget.asset?.tahunBeli ?? '');
    _selectedTypeId = widget.asset?.typeId;
    _fetchTypes();
  }

  void _fetchTypes() async {
    try {
      final state = context.read<AuthCubit>().state;
      if (state is Authenticated) {
        final types = await _apiService.getTypes(state.token);
        setState(() {
          _types = types;
          if (_selectedTypeId == null && _types.isNotEmpty) {
            _selectedTypeId = _types[0].id;
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal load tipe aset')));
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final state = context.read<AuthCubit>().state;
        if (state is Authenticated) {
          final data = {
            'type_id': _selectedTypeId,
            'nama_aset': _namaAsetCtrl.text,
            'spesifikasi': _spesifikasiCtrl.text,
            'tahun_beli': _tahunBeliCtrl.text,
          };

          if (widget.asset == null) {
            await _apiService.createAsset(state.token, data);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Aset Ditambahkan')));
          } else {
            await _apiService.updateAsset(state.token, widget.asset!.id, data);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Aset Diperbarui')));
          }
          Navigator.pop(context, true); // Return true to trigger refresh
        }
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.asset == null ? 'Tambah Aset' : 'Edit Aset')),
      body: _isLoading 
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    DropdownButtonFormField<int>(
                      value: _selectedTypeId,
                      decoration: InputDecoration(labelText: 'Tipe Aset', border: OutlineInputBorder()),
                      items: _types.map((t) => DropdownMenuItem(value: t.id, child: Text(t.namaTipe))).toList(),
                      onChanged: (val) => setState(() => _selectedTypeId = val),
                      validator: (val) => val == null ? 'Pilih tipe aset' : null,
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _namaAsetCtrl,
                      decoration: InputDecoration(labelText: 'Nama Aset', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _spesifikasiCtrl,
                      decoration: InputDecoration(labelText: 'Spesifikasi', border: OutlineInputBorder()),
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _tahunBeliCtrl,
                      decoration: InputDecoration(labelText: 'Tahun Beli', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _submit,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text('Simpan', style: TextStyle(fontSize: 18)),
                      ),
                    )
                  ],
                ),
              ),
            ),
    );
  }
}
