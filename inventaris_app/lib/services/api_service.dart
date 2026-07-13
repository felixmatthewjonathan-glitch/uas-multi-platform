import 'package:dio/dio.dart';
import '../models/asset_model.dart';

class ApiService {
  final Dio _dio = Dio();
  final String baseUrl = 'http://localhost:3000/api';

  Future<List<AssetModel>> getAssets(String token) async {
    try {
      final response = await _dio.get(
        '$baseUrl/asset',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      
      final List data = response.data['data'];
      return data.map((json) => AssetModel.fromJson(json)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('404 Not Found: Salah alamat URL');
      }
      throw Exception('Gagal mengambil data aset');
    }
  }

  Future<List<TypeModel>> getTypes(String token) async {
    try {
      final response = await _dio.get(
        '$baseUrl/item_type',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      
      final List data = response.data['data'];
      return data.map((json) => TypeModel.fromJson(json)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('404 Not Found: Salah alamat URL');
      }
      throw Exception('Gagal mengambil data tipe');
    }
  }

  Future<void> createAsset(String token, Map<String, dynamic> data) async {
    try {
      await _dio.post(
        '$baseUrl/asset',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: data,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) throw Exception('400 Bad Request: Data salah');
      if (e.response?.statusCode == 500) throw Exception('500 Internal Server Error');
      throw Exception('Gagal tambah data');
    }
  }

  Future<void> updateAsset(String token, int id, Map<String, dynamic> data) async {
    try {
      await _dio.put(
        '$baseUrl/asset/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: data,
      );
    } on DioException catch (e) {
      throw Exception('Gagal update data');
    }
  }

  Future<void> deleteAsset(String token, int id) async {
    try {
      await _dio.delete(
        '$baseUrl/asset/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw Exception('Gagal hapus data');
    }
  }
}
