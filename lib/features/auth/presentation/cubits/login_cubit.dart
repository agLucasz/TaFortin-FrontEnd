import '../../domain/usecases/login_usecase.dart';
import 'auth_form_cubit.dart';

class LoginCubit extends AuthFormCubit {
  LoginCubit(this._login);

  final LoginUseCase _login;

  Future<void> submit({required String email, required String password}) {
    return submitWith(() => _login(email: email, password: password));
  }
}
