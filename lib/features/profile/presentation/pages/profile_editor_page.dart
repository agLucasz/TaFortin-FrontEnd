import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/masks.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_pill.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/form_error_message.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../domain/entities/profile_draft.dart';
import '../../domain/entities/user_profile.dart';
import '../cubits/profile_editor_cubit.dart';
import '../cubits/profile_editor_state.dart';
import '../widgets/option_tile.dart';

/// Cadastro completo do usuário (criação e edição). Ao salvar, fecha
/// devolvendo `true`.
class ProfileEditorPage extends StatefulWidget {
  const ProfileEditorPage({super.key});

  @override
  State<ProfileEditorPage> createState() => _ProfileEditorPageState();
}

class _ProfileEditorPageState extends State<ProfileEditorPage> {
  static const _maxContentWidth = 560.0;

  final _documentController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _addressController = TextEditingController();
  final _neighborhoodController = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _documentController,
      _phoneController,
      _birthDateController,
      _heightController,
      _weightController,
      _zipCodeController,
      _addressController,
      _neighborhoodController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Preenche os campos com o cadastro carregado (só na abertura).
  void _fillFields(ProfileDraft draft) {
    _documentController.text = Formatters.cpf(draft.document);
    _phoneController.text = Formatters.phone(draft.phoneNumber);
    _birthDateController.text = Masks.apply(draft.birthDate, Masks.date);
    _heightController.text = draft.height;
    _weightController.text = draft.weight;
    _zipCodeController.text = Formatters.zipCode(draft.zipCode);
    _fillAddress(draft);
  }

  /// Endereço e bairro preenchidos pelo CEP.
  void _fillAddress(ProfileDraft draft) {
    _addressController.text = draft.address;
    _neighborhoodController.text = draft.neighborhood;
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text('As alterações do seu cadastro ainda não foram salvas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar editando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );

    if ((discard ?? false) && mounted) {
      // `pop` ignora o `PopScope`, que só barra o "voltar" do sistema.
      Navigator.of(context).pop();
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ProfileEditorCubit>().save();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileEditorCubit, ProfileEditorState>(
          listenWhen: (previous, current) =>
              previous.status != current.status && current.status == ProfileEditorStatus.ready,
          listener: (context, state) => _fillFields(state.draft),
        ),
        BlocListener<ProfileEditorCubit, ProfileEditorState>(
          listenWhen: (previous, current) => previous.autofillCount != current.autofillCount,
          listener: (context, state) => _fillAddress(state.draft),
        ),
        BlocListener<ProfileEditorCubit, ProfileEditorState>(
          listenWhen: (previous, current) => !previous.isSaved && current.isSaved,
          listener: (context, state) => context.pop(true),
        ),
      ],
      child: BlocBuilder<ProfileEditorCubit, ProfileEditorState>(
        builder: (context, state) {
          final isReady = state.status == ProfileEditorStatus.ready;

          return PopScope(
            canPop: !state.hasUnsavedChanges,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                _confirmDiscard();
              }
            },
            child: Scaffold(
              body: SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                          child: Row(
                            children: [
                              CircleIconButton(
                                icon: Icons.chevron_left,
                                tooltip: 'Voltar',
                                size: 38,
                                // `maybePop` respeita o aviso de alterações não salvas.
                                onPressed: () => Navigator.of(context).maybePop(),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: isReady
                              ? _EditorContent(
                                  state: state,
                                  documentController: _documentController,
                                  phoneController: _phoneController,
                                  birthDateController: _birthDateController,
                                  heightController: _heightController,
                                  weightController: _weightController,
                                  zipCodeController: _zipCodeController,
                                  addressController: _addressController,
                                  neighborhoodController: _neighborhoodController,
                                )
                              : _LoadingOrError(state: state),
                        ),
                        if (isReady)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // O formulário é longo: avisa perto do botão
                                // quando há campo com erro fora da tela.
                                if (state.fieldErrors.isNotEmpty) ...[
                                  Text(
                                    'Revise os campos destacados.',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: AppColors.error),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                                LoadingButton(
                                  label: state.isNew ? 'Salvar cadastro' : 'Salvar alterações',
                                  isLoading: state.isSaving,
                                  onPressed: _submit,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EditorContent extends StatelessWidget {
  const _EditorContent({
    required this.state,
    required this.documentController,
    required this.phoneController,
    required this.birthDateController,
    required this.heightController,
    required this.weightController,
    required this.zipCodeController,
    required this.addressController,
    required this.neighborhoodController,
  });

  final ProfileEditorState state;
  final TextEditingController documentController;
  final TextEditingController phoneController;
  final TextEditingController birthDateController;
  final TextEditingController heightController;
  final TextEditingController weightController;
  final TextEditingController zipCodeController;
  final TextEditingController addressController;
  final TextEditingController neighborhoodController;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileEditorCubit>();
    final textTheme = Theme.of(context).textTheme;
    final draft = state.draft;
    final enabled = !state.isSaving;
    final digitsOnly = [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(3),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(
          state.isNew ? 'Complete seu cadastro' : 'Editar perfil',
          style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Com esses dados o TaFortin ajusta treinos, metas e dieta para você.',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        if (state.saveError != null) ...[
          const SizedBox(height: 20),
          FormErrorMessage(state.saveError!),
        ],
        const _SectionTitle('Dados pessoais'),
        AppTextField(
          controller: documentController,
          label: 'CPF',
          hintText: '000.000.000-00',
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: [MaskedInputFormatter(Masks.cpf)],
          errorText: state.fieldError(ProfileField.document),
          onChanged: cubit.documentChanged,
          enabled: enabled,
        ),
        const SizedBox(height: 20),
        AppTextField(
          controller: phoneController,
          label: 'Telefone',
          hintText: '(00) 00000-0000',
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [MaskedInputFormatter.phone()],
          errorText: state.fieldError(ProfileField.phoneNumber),
          onChanged: cubit.phoneNumberChanged,
          enabled: enabled,
        ),
        const SizedBox(height: 20),
        AppTextField(
          controller: birthDateController,
          label: 'Data de nascimento',
          hintText: 'dd/mm/aaaa',
          keyboardType: TextInputType.datetime,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.birthday],
          inputFormatters: [MaskedInputFormatter(Masks.date)],
          errorText: state.fieldError(ProfileField.birthDate),
          onChanged: cubit.birthDateChanged,
          enabled: enabled,
        ),
        const SizedBox(height: 20),
        Text('GÊNERO', style: AppTypography.label),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final gender in Gender.values)
              ChoicePill(
                label: gender.label,
                height: 40,
                selected: draft.gender == gender,
                onTap: enabled ? () => cubit.genderSelected(gender) : null,
              ),
          ],
        ),
        _ChoiceError(state.fieldError(ProfileField.gender)),
        const _SectionTitle('Corpo'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                controller: heightController,
                label: 'Altura (cm)',
                hintText: '175',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: digitsOnly,
                errorText: state.fieldError(ProfileField.height),
                onChanged: cubit.heightChanged,
                enabled: enabled,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                controller: weightController,
                label: 'Peso (kg)',
                hintText: '70',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: digitsOnly,
                errorText: state.fieldError(ProfileField.weight),
                onChanged: cubit.weightChanged,
                enabled: enabled,
              ),
            ),
          ],
        ),
        const _SectionTitle('Objetivo'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final goal in FitnessGoal.values)
              ChoicePill(
                label: goal.label,
                height: 40,
                selected: draft.goal == goal,
                onTap: enabled ? () => cubit.goalSelected(goal) : null,
              ),
          ],
        ),
        _ChoiceError(state.fieldError(ProfileField.goal)),
        const _SectionTitle('Nível de atividade'),
        for (final level in ActivityLevel.values) ...[
          OptionTile(
            title: level.label,
            description: level.description,
            selected: draft.activityLevel == level,
            onTap: enabled ? () => cubit.activityLevelSelected(level) : null,
          ),
          const SizedBox(height: 8),
        ],
        _ChoiceError(state.fieldError(ProfileField.activityLevel)),
        const _SectionTitle('Endereço'),
        AppTextField(
          controller: zipCodeController,
          label: 'CEP',
          hintText: '00000-000',
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.postalCode],
          inputFormatters: [MaskedInputFormatter(Masks.zipCode)],
          errorText: state.fieldError(ProfileField.zipCode),
          onChanged: cubit.zipCodeChanged,
          enabled: enabled,
          suffix: _ZipCodeStatusIcon(
            status: state.zipCodeLookup,
            onRetry: cubit.retryZipCodeLookup,
          ),
        ),
        const SizedBox(height: 8),
        _ZipCodeCaption(state: state),
        const SizedBox(height: 20),
        AppTextField(
          controller: addressController,
          label: 'Endereço',
          hintText: 'Rua, número e complemento',
          keyboardType: TextInputType.streetAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.streetAddressLine1],
          errorText: state.fieldError(ProfileField.address),
          onChanged: cubit.addressChanged,
          enabled: enabled,
        ),
        const SizedBox(height: 20),
        AppTextField(
          controller: neighborhoodController,
          label: 'Bairro',
          hintText: 'Seu bairro',
          textInputAction: TextInputAction.done,
          errorText: state.fieldError(ProfileField.neighborhood),
          onChanged: cubit.neighborhoodChanged,
          enabled: enabled,
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 36, bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Erro de um grupo de opções (não há campo de texto para exibi-lo).
class _ChoiceError extends StatelessWidget {
  const _ChoiceError(this.message);

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        message!,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.error),
      ),
    );
  }
}

class _ZipCodeStatusIcon extends StatelessWidget {
  const _ZipCodeStatusIcon({required this.status, required this.onRetry});

  final ZipCodeLookupStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      ZipCodeLookupStatus.searching => const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      ZipCodeLookupStatus.found => const Icon(Icons.check_rounded, color: AppColors.success),
      ZipCodeLookupStatus.failed => IconButton(
        tooltip: 'Buscar CEP de novo',
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
      ),
      ZipCodeLookupStatus.idle || ZipCodeLookupStatus.notFound => const SizedBox.shrink(),
    };
  }
}

/// Cidade e estado do CEP, que não são digitados.
class _ZipCodeCaption extends StatelessWidget {
  const _ZipCodeCaption({required this.state});

  final ProfileEditorState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final draft = state.draft;

    final (text, color) = switch (state.zipCodeLookup) {
      ZipCodeLookupStatus.found when draft.hasCityAndState => (
        '${draft.city} · ${draft.state}',
        AppColors.textSecondary,
      ),
      ZipCodeLookupStatus.failed => (
        state.zipCodeLookupError ?? 'Não foi possível buscar o CEP.',
        AppColors.warning,
      ),
      ZipCodeLookupStatus.searching => ('Buscando endereço...', AppColors.textMuted),
      _ => ('Digite o CEP para preencher cidade, estado e bairro.', AppColors.textMuted),
    };

    return Text(text, style: textTheme.bodySmall?.copyWith(color: color));
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.state});

  final ProfileEditorState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != ProfileEditorStatus.failure) {
      return const Center(
        child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Não foi possível abrir seu cadastro',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              state.errorMessage ?? '',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => context.read<ProfileEditorCubit>().retry(),
              icon: const Icon(Icons.refresh, size: 20),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
