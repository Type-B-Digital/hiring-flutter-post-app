import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newsbay/app/di/injection_container.dart' as di;
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/theme/app_theme.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_event.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_state.dart';
import 'package:newsbay/features/auth/presentation/pages/login_page.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_bloc.dart';
import 'package:newsbay/features/posts/presentation/pages/dashboard_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => di.getIt<AuthBloc>()..add(const AuthCheckRequested()),
        ),
        BlocProvider<PostsBloc>(
          create: (_) => di.getIt<PostsBloc>(),
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appTitle,
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return const DashboardPage();
            }
            return const LoginPage();
          },
        ),
      ),
    );
  }
}
