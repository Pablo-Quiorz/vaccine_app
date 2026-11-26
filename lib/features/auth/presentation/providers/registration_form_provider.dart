import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:formz/formz.dart';
import 'package:intl/intl.dart';
import 'package:my_vaccine_app/features/auth/domain/entities/register_user_request/register_user_request.dart';
import 'package:my_vaccine_app/features/auth/infrastructure/errors/auth_errors.dart';
import 'package:my_vaccine_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:my_vaccine_app/features/auth/presentation/screens/register/widgets/birthdate.dart';
import 'package:my_vaccine_app/features/auth/presentation/screens/register/widgets/first_name.dart';
import 'package:my_vaccine_app/features/auth/presentation/screens/register/widgets/last_name.dart';
import 'package:my_vaccine_app/features/shared/infrastructure/inputs/email.dart';
import 'package:my_vaccine_app/features/shared/infrastructure/inputs/password.dart';

final registrationFormProvider = StateNotifierProvider.autoDispose<
    RegistrationFormNotifier, RegistrationFormState>((ref) {
  final registerUserCallback = ref.watch(authProvider.notifier).registerUser;

  return RegistrationFormNotifier(registerUserCallback);
});

class RegistrationFormNotifier extends StateNotifier<RegistrationFormState> {
  final Future<bool> Function(RegisterUserRequest) registerUserCallback;
  RegistrationFormNotifier(this.registerUserCallback)
      : super(RegistrationFormState());

  void onFirstNameChanged(String value) {
    final firstName = FirstName.dirty(value);
    state = state.copyWith(
      firstName: firstName,
      errorMessage: '',
      isValid: _validateAll(firstName: firstName),
    );
  }

  void onLastNameChanged(String value) {
    final lastName = LastName.dirty(value);
    state = state.copyWith(
      lastName: lastName,
      errorMessage: '',
      isValid: _validateAll(lastName: lastName),
    );
  }

  void onEmailChanged(String value) {
    final email = Email.dirty(value);
    state = state.copyWith(
      email: email,
      errorMessage: '',
      isValid: _validateAll(email: email),
    );
  }

  void onPasswordChanged(String value) {
    final password = Password.dirty(value);
    final confirmPassword = state.confirmPassword.isPure
        ? state.confirmPassword
        : Password.dirty(state.confirmPassword.value);
    state = state.copyWith(
      password: password,
      confirmPassword: confirmPassword,
      errorMessage: '',
      isValid: _validateAll(
        password: password,
        confirmPassword: confirmPassword,
      ),
    );
  }

  void onConfirmPasswordChanged(String value) {
    final confirmPassword = Password.dirty(value);
    state = state.copyWith(
      confirmPassword: confirmPassword,
      errorMessage: '',
      isValid: _validateAll(confirmPassword: confirmPassword),
    );
  }

  void onBirthdateChanged(DateTime value) {
    final birthdate = Birthdate.dirty(DateFormat('yyyy-MM-dd').format(value));
    state = state.copyWith(
      birthdate: birthdate,
      errorMessage: '',
      isValid: _validateAll(birthdate: birthdate),
    );
  }

  bool _validateAll({
    FirstName? firstName,
    LastName? lastName,
    Email? email,
    Password? password,
    Password? confirmPassword,
    Birthdate? birthdate,
  }) {
    final fn = firstName ?? state.firstName;
    final ln = lastName ?? state.lastName;
    final em = email ?? state.email;
    final pw = password ?? state.password;
    final cpw = confirmPassword ?? state.confirmPassword;
    final bd = birthdate ?? state.birthdate;

    final formzValid = Formz.validate([fn, ln, em, pw, cpw, bd]);
    return formzValid && pw.value == cpw.value;
  }

  Future<void> onFormSubmit() async {
    _touchEveryField();
    if (!state.isValid) return;

    state = state.copyWith(isPosting: true, errorMessage: '');

    final registerUserRequest = RegisterUserRequest(
      username: state.email.value.trim(),
      password: state.password.value,
      firstName: state.firstName.value.trim(),
      lastName: state.lastName.value.trim(),
      birthdate: DateTime.parse(state.birthdate.value),
    );

    try {
      final success = await registerUserCallback(registerUserRequest);
      state = state.copyWith(
        isPosting: false,
        isRegistered: success,
      );
    } on CustomError catch (e) {
      state = state.copyWith(
        isPosting: false,
        errorMessage: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isPosting: false,
        errorMessage: 'No se pudo completar el registro',
      );
    }
  }

  void _touchEveryField() {
    final firstName = FirstName.dirty(state.firstName.value);
    final lastName = LastName.dirty(state.lastName.value);
    final email = Email.dirty(state.email.value);
    final password = Password.dirty(state.password.value);
    final confirmPassword = Password.dirty(state.confirmPassword.value);
    final birthdate = Birthdate.dirty(state.birthdate.value);

    state = state.copyWith(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      birthdate: birthdate,
      isValid: _validateAll(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        birthdate: birthdate,
      ),
      isFormPosted: true,
    );
  }
}

class RegistrationFormState {
  final FirstName firstName;
  final LastName lastName;
  final Email email;
  final Password password;
  final Password confirmPassword;
  final Birthdate birthdate;
  final bool isValid;
  final bool isFormPosted;
  final bool isPosting;
  final bool isRegistered;
  final String errorMessage;

  RegistrationFormState({
    this.firstName = const FirstName.pure(),
    this.lastName = const LastName.pure(),
    this.email = const Email.pure(),
    this.password = const Password.pure(),
    this.confirmPassword = const Password.pure(),
    this.birthdate = const Birthdate.pure(),
    this.isValid = false,
    this.isFormPosted = false,
    this.isPosting = false,
    this.isRegistered = false,
    this.errorMessage = '',
  });

  String? get confirmPasswordErrorMessage {
    if (!isFormPosted && confirmPassword.isPure) return null;
    if (confirmPassword.errorMessage != null) {
      return confirmPassword.errorMessage;
    }
    if (password.value != confirmPassword.value) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  RegistrationFormState copyWith({
    FirstName? firstName,
    LastName? lastName,
    Email? email,
    Password? password,
    Password? confirmPassword,
    Birthdate? birthdate,
    bool? isValid,
    bool? isFormPosted,
    bool? isPosting,
    bool? isRegistered,
    String? errorMessage,
  }) {
    return RegistrationFormState(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      birthdate: birthdate ?? this.birthdate,
      isValid: isValid ?? this.isValid,
      isFormPosted: isFormPosted ?? this.isFormPosted,
      isPosting: isPosting ?? this.isPosting,
      isRegistered: isRegistered ?? this.isRegistered,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
