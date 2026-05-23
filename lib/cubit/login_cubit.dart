import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/app_strings.dart';
import '../repo/auth_repo.dart';
import '../states/login_state.dart';
import '../utils/api_exception.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._authRepo) : super(const LoginInitial());

  final AuthRepo _authRepo;

  Future<void> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      emit(const LoginFailure('Please enter email and password'));
      return;
    }

    emit(const LoginLoading());
    try {
      await _authRepo.login(email: email.trim(), password: password);
      emit(const LoginSuccess());
    } on ApiException catch (e) {
      emit(LoginFailure(e.message));
    } catch (e) {
      emit(LoginFailure(
        e is Exception ? e.toString().replaceFirst('Exception: ', '') : AppStrings.loginFailed,
      ));
    }
  }
}
