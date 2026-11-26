import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:my_vaccine_app/config/constants/environment.dart';
import 'package:my_vaccine_app/features/auth/domain/datasources/auth_datasource.dart';
import 'package:my_vaccine_app/features/auth/domain/entities/register_user_request/register_user_request.dart';
import 'package:my_vaccine_app/features/auth/domain/entities/user_info/user_info.dart';
import 'package:my_vaccine_app/features/auth/infrastructure/errors/auth_errors.dart';

class AuthDataSourceImpl extends AuthDataSource {
  final dio = Dio(
    BaseOptions(
      baseUrl: Environment.apiUrl,
    ),
  );

  @override
  Future<UserPhotoResult> login(String email, String password) async {
    try {
      final response = await dio.post(
        '/api/auth/login',
        data: {'username': email, 'password': password},
      );
      final responseFull = response.data;
      final token = responseFull['token'] as String? ?? '';
      final userInfo = await getUserInfoAuth(token);
      final combinedUserInfo = {
        'token': token,
        'expiration': responseFull['expiration'],
        ...userInfo?.toJson() ?? {},
      };
      final user = UserInfo.fromJson({
        ...combinedUserInfo,
        'token': token,
        'expiration': responseFull['expiration'],
      });
      final userPhotoProfile = await getUserPhotoProfile(token);

      return UserPhotoResult(user: user, photo: userPhotoProfile);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 400) {
        final data = e.response?.data;
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Credenciales incorrectas';
        throw CustomError(msg);
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw CustomError('Revisar conexión con el servidor');
      }
      throw CustomError('Error al iniciar sesión');
    } catch (e) {
      if (e is CustomError) rethrow;
      throw Exception();
    }
  }

  @override
  Future register(RegisterUserRequest registerUserRequest) async {
    const url = '/api/Auth/register';
    try {
      final response = await dio.post(
        url,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'accept': '*/*',
          },
        ),
        data: registerUserRequest.toJson(),
      );
      final data = response.data;
      if (data is Map && data['isSuccess'] == false) {
        final errors = data['errors'];
        final errorText = (errors is List && errors.isNotEmpty)
            ? errors.join(', ')
            : 'No fue posible registrar el usuario';
        throw CustomError(errorText);
      }
      return data;
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['errors'] != null) {
        throw CustomError(data['errors'].toString());
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw CustomError('Revisar conexión con el servidor');
      }
      throw CustomError(
        'Error al registrar usuario: ${e.response?.statusMessage ?? e.message}',
      );
    }
  }

  @override
  Future<UserInfo> checkAuthStatus(String token) async {
    try {
      final response = await dio.post(
        '/api/auth/refresh-token',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      final responseFull = response.data;
      final refreshedToken = (responseFull['token'] as String?) ?? token;
      final userInfo = await getUserInfoAuth(refreshedToken);
      return UserInfo.fromJson({
        ...userInfo?.toJson() ?? {},
        'token': refreshedToken,
        'expiration': responseFull['expiration'],
      });
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw CustomError(
          e.response?.data['message'] ?? 'Sesión expirada',
        );
      }
      if (e.type == DioExceptionType.connectionTimeout) {
        throw CustomError('Revisar conexión a internet');
      }
      throw Exception();
    } catch (e) {
      throw Exception();
    }
  }

  @override
  Future<UserInfo?> getUserInfoAuth(String token) async {
    try {
      final response = await dio.get(
        '/api/auth/user-info',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      final responseFull = response.data;
      final user = UserInfo.fromJson(responseFull);
      return user;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw CustomError(
          e.response?.data['message'] ?? 'Credenciales incorrectas',
        );
      }
      if (e.type == DioExceptionType.connectionTimeout) {
        throw CustomError('Revisar conexión a internet');
      }
      throw Exception();
    } catch (e) {
      throw Exception();
    }
  }

  @override
  Future<Image?> getUserPhotoProfile(String token) async {
    try {
      if (token.isEmpty) throw Exception('Token vacío');

      final response = await dio.get(
        '/api/auth/get-user-photo-profile',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          responseType: ResponseType.bytes,
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final bytes = response.data as List<int>;
        if (bytes.isEmpty) return null;
        return Image.memory(Uint8List.fromList(bytes));
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
