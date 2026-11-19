import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widgets/app_password_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_error_message.dart';
import '../../../../core/widgets/loading_button.dart';
import '../cubits/auth_form_state.dart';
import '../cubits/login_cubit.dart';
import '../cubits/session_cubit.dart';
import '../widgets/auth_alternative_action.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<LoginCubit>().submit(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _onStateChanged(BuildContext context, AuthFormState state) {
    if (state.status == AuthFormStatus.success) {
      TextInput.finishAutofillContext();
      context.read<SessionCubit>().authenticated(state.session!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, AuthFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        final cubit = context.read<LoginCubit>();

        return AuthLayout(
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(),
                  const SizedBox(height: 48),
                  AppTextField(
                    controller: _emailController,
                    label: 'E-mail',
                    hintText: 'seu@email.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    enabled: !state.isSubmitting,
                    validator: Validators.email,
                    errorText: state.fieldError('email'),
                    onChanged: (_) => cubit.clearFieldError('email'),
                  ),
                  const SizedBox(height: 20),
                  AppPasswordField(
                    controller: _passwordController,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    enabled: !state.isSubmitting,
                    validator: (value) =>
                        Validators.required(value, message: 'A senha é obrigatória.'),
                    errorText: state.fieldError('password'),
                    onChanged: (_) => cubit.clearFieldError('password'),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 20),
                    FormErrorMessage(state.errorMessage!),
                  ],
                  const SizedBox(height: 28),
                  LoadingButton(label: 'Entrar', isLoading: state.isSubmitting, onPressed: _submit),
                  const SizedBox(height: 32),
                  AuthAlternativeAction(
                    label: 'Criar conta',
                    onPressed: state.isSubmitting ? null : () => context.push(AppRoutes.register),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
