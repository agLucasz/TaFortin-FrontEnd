import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/presentation/cubits/session_cubit.dart';
import 'di/injection.dart';
import 'router/app_router.dart';

class TaFortinApp extends StatefulWidget {
  const TaFortinApp({super.key});

  @override
  State<TaFortinApp> createState() => _TaFortinAppState();
}

class _TaFortinAppState extends State<TaFortinApp> {
  late final SessionCubit _sessionCubit = sl<SessionCubit>()..restore();
  late final AppRouter _router = AppRouter(_sessionCubit);

  @override
  void dispose() {
    _router.dispose();
    _sessionCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _sessionCubit,
      child: MaterialApp.router(
        title: 'TaFortin',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        routerConfig: _router.config,
      ),
    );
  }
}
