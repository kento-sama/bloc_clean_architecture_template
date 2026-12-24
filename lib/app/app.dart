import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/brand/brand.dart';
import '../core/brand/brand_theme.dart';
import '../core/di.dart';
import '../features/auth/presentation/bloc/session_bloc.dart';

/// Call `registerApp` first.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: di<SessionBloc>(),
    child: MaterialApp.router(
      title: Brand.name,
      debugShowCheckedModeBanner: false,
      theme: brandLightTheme,
      darkTheme: brandDarkTheme,
      routerConfig: di<GoRouter>(),
    ),
  );
}
