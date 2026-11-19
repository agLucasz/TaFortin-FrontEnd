import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/domain/entities/auth_session.dart';
import '../../../auth/presentation/cubits/session_cubit.dart';
import '../../domain/entities/user_profile.dart';
import '../cubits/profile_cubit.dart';
import '../cubits/profile_state.dart';

/// Aba Perfil: conta, resumo do cadastro (ou convite para completá-lo) e
/// saída da conta.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.now});

  /// Data usada para a idade; fixa nos testes.
  final DateTime? now;

  static const _maxContentWidth = 560.0;

  /// Abre o cadastro e confirma ao voltar. O resumo se atualiza sozinho pelo
  /// aviso de alteração do repositório.
  static Future<void> _openEditor(BuildContext context, {required bool isNew}) async {
    final messenger = ScaffoldMessenger.of(context);

    final saved = await context.push<bool>(AppRoutes.editProfile);

    if (saved ?? false) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(isNew ? 'Cadastro concluído.' : 'Perfil atualizado.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select((SessionCubit cubit) => cubit.state.session);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == ProfileStatus.failure &&
              current.hasLoaded,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!))),
          builder: (context, state) {
            final profile = state.profile;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: RefreshIndicator(
                  color: AppColors.textPrimary,
                  backgroundColor: AppColors.surfaceElevated,
                  onRefresh: () => context.read<ProfileCubit>().load(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      _AccountHeader(session: session),
                      if (!state.hasLoaded)
                        _LoadingOrError(state: state)
                      else if (profile == null)
                        _CompleteProfileCard(onComplete: () => _openEditor(context, isNew: true))
                      else ...[
                        const SizedBox(height: 24),
                        _BodyStats(profile: profile, today: now ?? DateTime.now()),
                        _ProfileSection(
                          title: 'Objetivo',
                          rows: [
                            ('Objetivo', profile.goal?.label ?? '—'),
                            ('Nível de atividade', profile.activityLevel?.label ?? '—'),
                          ],
                        ),
                        _ProfileSection(
                          title: 'Dados pessoais',
                          rows: [
                            ('CPF', Formatters.cpf(profile.document)),
                            ('Telefone', Formatters.phone(profile.phoneNumber)),
                            ('Nascimento', Formatters.date(profile.birthDate)),
                            ('Gênero', profile.gender?.label ?? '—'),
                          ],
                        ),
                        _ProfileSection(
                          title: 'Endereço',
                          rows: [
                            ('Endereço', profile.address),
                            ('Bairro', profile.neighborhood),
                            ('Cidade', '${profile.city} · ${profile.state}'),
                            ('CEP', Formatters.zipCode(profile.zipCode)),
                          ],
                        ),
                        const SizedBox(height: 28),
                        OutlinedButton.icon(
                          onPressed: () => _openEditor(context, isNew: false),
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          label: const Text('Editar perfil'),
                        ),
                      ],
                      const SizedBox(height: 32),
                      TextButton.icon(
                        onPressed: () => context.read<SessionCubit>().logout(),
                        icon: const Icon(Icons.logout, size: 20),
                        label: const Text('Sair da conta'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Nome, e-mail e plano, que vêm da sessão.
class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.session});

  final AuthSession? session;

  String get _initials {
    final words = (session?.name ?? '').trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) {
      return '?';
    }
    final first = words.first[0];
    final last = words.length > 1 ? words.last[0] : '';
    return '$first$last'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final plan = session?.plan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Perfil', style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.surfaceElevated,
                shape: BoxShape.circle,
              ),
              child: Text(
                _initials,
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    session?.email ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            if (plan != null && plan.isNotEmpty) ...[
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(plan.toUpperCase(), style: AppTypography.label),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _CompleteProfileCard extends StatelessWidget {
  const _CompleteProfileCard({required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.badge_outlined, size: 32, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            'Complete seu cadastro',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Altura, peso, objetivo e nível de atividade deixam treinos, metas e dieta '
            'do seu jeito. Leva menos de 2 minutos.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: onComplete, child: const Text('Completar cadastro')),
        ],
      ),
    );
  }
}

/// Idade, altura, peso e IMC lado a lado.
class _BodyStats extends StatelessWidget {
  const _BodyStats({required this.profile, required this.today});

  final UserProfile profile;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('IDADE', '${profile.ageAt(today)}', 'anos'),
      ('ALTURA', '${profile.height}', 'cm'),
      ('PESO', '${profile.weight}', 'kg'),
      ('IMC', Formatters.decimal(profile.bmi), null),
    ];

    return Row(
      children: [
        for (final (index, (label, value, unit)) in stats.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: _StatTile(label: label, value: value, unit: unit),
          ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value, this.unit});

  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: value,
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                children: [
                  if (unit != null)
                    TextSpan(
                      text: ' $unit',
                      style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Text(title.toUpperCase(), style: AppTypography.label),
        const SizedBox(height: 8),
        for (final (label, value) in rows) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 128,
                  child: Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                  ),
                ),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
        const Divider(),
      ],
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != ProfileStatus.failure) {
      return const Padding(
        padding: EdgeInsets.only(top: 96),
        child: Center(
          child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          Text(
            'Não foi possível carregar seu cadastro',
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
            onPressed: () => context.read<ProfileCubit>().load(),
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
