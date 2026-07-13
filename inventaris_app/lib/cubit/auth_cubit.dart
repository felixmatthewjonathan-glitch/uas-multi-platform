import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final String baseUrl = 'http://localhost:3000/api';
  final Dio _dio = Dio();

  void checkAuthStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null) {
        emit(Authenticated(token));
      } else {
        emit(AuthInitial());
      }
    } catch (e) {
      emit(AuthInitial());
    }
  }

  Future<void> login(String username, String password) async {
    emit(AuthLoading());
    try {
      final response = await _dio.post(
        '$baseUrl/login',
        data: {'username': username, 'password': password},
      );

      if (response.statusCode == 200) {
        final token = response.data['token'];
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);

        emit(Authenticated(token));
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        if (statusCode == 400) {
          emit(AuthError('400 Bad Request: Data kosong/salah'));
        } else if (statusCode == 401) {
          emit(AuthError('401 Unauthorized: Kredensial tidak valid'));
        } else if (statusCode == 404) {
          emit(AuthError('404 Not Found: Salah alamat URL'));
        } else if (statusCode == 500) {
          emit(AuthError('500 Internal Server Error: Server crash'));
        } else {
          emit(AuthError(e.response!.data['message'] ?? 'Login gagal'));
        }
      } else {
        emit(AuthError('Terjadi kesalahan jaringan (Server Down)'));
      }
    } catch (e) {
      emit(AuthError('Terjadi kesalahan tidak terduga'));
    }
  }

  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    emit(AuthInitial());
  }
}
