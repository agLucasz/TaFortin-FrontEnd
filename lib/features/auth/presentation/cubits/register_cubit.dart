import '../../domain/usecases/register_usecase.dart';
import 'auth_form_cubit.dart';

class RegisterCubit extends AuthFormCubit {
  RegisterCubit(this._register);

  final RegisterUseCase _register;

  Future<void> submit({required String name, required String email, required String password}) {
    return submitWith(() => _register(name: name, email: email, password: password));
  }
}
