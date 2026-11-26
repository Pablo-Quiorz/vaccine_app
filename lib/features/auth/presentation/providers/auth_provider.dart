import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_vaccine_app/features/auth/domain/entities/register_user_request/register_user_request.dart';
import 'package:my_vaccine_app/features/auth/domain/entities/user_info/user_info.dart';
import 'package:my_vaccine_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:my_vaccine_app/features/auth/infrastructure/errors/auth_errors.dart';
import 'package:my_vaccine_app/features/auth/infrastructure/repositories/auth_repository_impl.dart';
import 'package:my_vaccine_app/features/shared/infrastructure/services/key_value_storage_service.dart';
import 'package:my_vaccine_app/features/shared/infrastructure/services/key_value_storage_service_impl.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = AuthRepositoryImpl();
  final keyValueStorageService = KeyValueStorageServiceImpl();

  return AuthNotifier(
    authRepository: authRepository,
    keyValueStorageService: keyValueStorageService,
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository authRepository;
  final KeyValueStorageService keyValueStorageService;

  AuthNotifier({
    required this.authRepository,
    required this.keyValueStorageService,
  }) : super(AuthState()) {
    checkAuthStatus();
  }

  Future<UserPhotoResult> loginUser(String email, String password) async {
    UserPhotoResult response = UserPhotoResult();
    try {
      response = await authRepository.login(email, password);

      if (response.user != null) {
        await _setLoggedUser(response.user!);
        _setuserProfilePhoto(response.user!, response.photo);
      }
    } on CustomError catch (e) {
      await logout(e.message);
    } catch (e) {
      await logout('Error no controlado al iniciar sesión');
    }
    return response;
  }

  Future<bool> registerUser(RegisterUserRequest registerUserRequest) async {
    await authRepository.register(registerUserRequest);
    return true;
  }

  void checkAuthStatus() async {
    final token = await keyValueStorageService.getValue<String>('token');
    if (token == null || token.isEmpty) return logout();

    try {
      final user = await authRepository.checkAuthStatus(token);
      final activeToken = user.token ?? token;
      final photo = await authRepository.getUserPhotoProfile(activeToken);
      await _setLoggedUser(user);
      _setuserProfilePhoto(user, photo);
    } catch (e) {
      await logout();
    }
  }

  Future<void> _setLoggedUser(UserInfo user) async {
    await keyValueStorageService.setKeyValue<String>('token', user.token ?? '');
    await keyValueStorageService.setKeyValue<String>(
      'userInfo',
      user.toString(),
    );
  }

  void _setuserProfilePhoto(UserInfo user, Image? userPhotoProfile) {
    state = state.copyWith(
      user: user,
      token: user.token,
      authStatus: AuthStatus.authenticated,
      errorMessage: '',
      userPhotoProfile: userPhotoProfile,
    );
  }

  void updateLocalProfilePhoto(Image photo) {
    state = state.copyWith(userPhotoProfile: photo);
  }

  Future<void> logout([String? errorMessage]) async {
    await keyValueStorageService.removeKey('token');
    await keyValueStorageService.removeKey('userInfo');

    state = AuthState(
      authStatus: AuthStatus.notAuthenticated,
      user: null,
      token: null,
      userPhotoProfile: null,
      errorMessage: errorMessage ?? '',
    );
  }
}

enum AuthStatus { checking, authenticated, notAuthenticated }

class AuthState {
  final AuthStatus authStatus;
  final UserInfo? user;
  final String errorMessage;
  final Image? userPhotoProfile;
  final String? token;

  AuthState({
    this.authStatus = AuthStatus.checking,
    this.user,
    this.errorMessage = '',
    this.token,
    this.userPhotoProfile,
  });

  AuthState copyWith({
    AuthStatus? authStatus,
    UserInfo? user,
    String? errorMessage,
    String? token,
    Image? userPhotoProfile,
  }) =>
      AuthState(
        authStatus: authStatus ?? this.authStatus,
        user: user ?? this.user,
        errorMessage: errorMessage ?? this.errorMessage,
        token: token ?? this.token,
        userPhotoProfile: userPhotoProfile ?? this.userPhotoProfile,
      );
}
