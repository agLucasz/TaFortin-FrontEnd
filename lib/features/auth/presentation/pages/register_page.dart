import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/validators/password_rules.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widgets/app_password_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_error_message.dart';
import '../../../../core/widgets/loading_button.dart';
import '../cubits/auth_form_state.dart';
import '../cubits/register_cubit.dart';
import '../cubits/session_cubit.dart';
import '../widgets/auth_alternative_action.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/password_requirements.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<RegisterCubit>().submit(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _goToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  void _onStateChanged(BuildContext context, AuthFormState state) {
    if (state.status == AuthFormStatus.success) {
      TextInput.finishAutofillContext();
      context.read<SessionCubit>().authenticated(state.session!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, AuthFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        final cubit = context.read<RegisterCubit>();

        return AuthLayout(
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(
                    title: 'Crie sua conta',
                    subtitle: 'Comece a acompanhar seus treinos e sua dieta.',
                  ),
                  const SizedBox(height: 32),
                  AppTextField(
                    controller: _nameController,
                    label: 'Nome',
                    hintText: 'Seu nome',
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    enabled: !state.isSubmitting,
                    validator: Validators.name,
                    errorText: state.fieldError('name'),
                    onChanged: (_) => cubit.clearFieldError('name'),
                  ),
                  const SizedBox(height: 20),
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
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    enabled: !state.isSubmitting,
                    validator: PasswordRules.validate,
                    errorText: state.fieldError('password'),
                    onChanged: (_) => cubit.clearFieldError('password'),
                  ),
                  const SizedBox(height: 12),
                  ListenableBuilder(
                    listenable: _passwordController,
                    builder: (context, _) =>
                        PasswordRequirements(password: _passwordController.text),
                  ),
                  const SizedBox(height: 20),
                  AppPasswordField(
                    controller: _confirmPasswordController,
                    label: 'Confirmar senha',
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    enabled: !state.isSubmitting,
                    validator: (value) =>
                        Validators.confirmPassword(value, _passwordController.text),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 20),
                    FormErrorMessage(state.errorMessage!),
                  ],
                  const SizedBox(height: 28),
                  LoadingButton(
                    label: 'Criar conta',
                    isLoading: state.isSubmitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 32),
                  AuthAlternativeAction(
                    label: 'Já tenho uma conta',
                    onPressed: state.isSubmitting ? null : _goToLogin,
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
