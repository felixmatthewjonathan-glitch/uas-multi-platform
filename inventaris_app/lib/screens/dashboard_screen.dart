import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../models/asset_model.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'form_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  List<AssetModel> _assets = [];
  Map<String, List<AssetModel>> _groupedAssets = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAssets();
  }

  void _fetchAssets() async {
    setState(() => _isLoading = true);
    try {
      final state = context.read<AuthCubit>().state;
      if (state is Authenticated) {
        final assets = await _apiService.getAssets(state.token);
        final grouped = <String, List<AssetModel>>{};
        for (final asset in assets) {
          final typeName = asset.namaTipe?.isNotEmpty == true
              ? asset.namaTipe!
              : 'Tanpa Tipe';
          grouped.putIfAbsent(typeName, () => []).add(asset);
        }
        setState(() {
          _assets = assets;
          _groupedAssets = grouped;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void _deleteAsset(int id) async {
    try {
      final state = context.read<AuthCubit>().state;
      if (state is Authenticated) {
        await _apiService.deleteAsset(state.token, id);
        _fetchAssets(); // Refresh
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Aset dihapus')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthInitial) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => LoginScreen()),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Dashboard Aset'),
          actions: [
            IconButton(
              icon: Icon(Icons.logout),
              onPressed: () {
                context.read<AuthCubit>().logout();
              },
            ),
          ],
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator())
            : _groupedAssets.isEmpty
            ? Center(child: Text('Tidak ada aset'))
            : ListView(
                padding: EdgeInsets.symmetric(vertical: 10),
                children: _groupedAssets.entries.map((entry) {
                  final typeName = entry.key;
                  final assets = entry.value;
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        childrenPadding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.category,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        title: Text(
                          typeName,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${assets.length} aset'),
                        children: assets.map((asset) {
                          return Card(
                            margin: EdgeInsets.symmetric(
                              horizontal: 0,
                              vertical: 6,
                            ),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(child: Icon(Icons.devices)),
                              title: Text(asset.namaAset),
                              subtitle: Text(
                                '${asset.tahunBeli} • ${asset.spesifikasi}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              FormScreen(asset: asset),
                                        ),
                                      );
                                      if (result == true) _fetchAssets();
                                    },
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (c) => AlertDialog(
                                          title: Text('Hapus Aset?'),
                                          content: Text(
                                            'Yakin ingin menghapus ${asset.namaAset}?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(c),
                                              child: Text('Batal'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(c);
                                                _deleteAsset(asset.id);
                                              },
                                              child: Text(
                                                'Hapus',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                }).toList(),
              ),
        floatingActionButton: FloatingActionButton(
          child: Icon(Icons.add),
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FormScreen()),
            );
            if (result == true) _fetchAssets();
          },
        ),
      ),
    );
  }
}
