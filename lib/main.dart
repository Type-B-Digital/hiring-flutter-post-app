import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_post_app/core/data/auth/APIs/auth_api_functions.dart';
import 'package:flutter_post_app/core/data/auth/apis/auth_local_storage_functions.dart';
import 'package:flutter_post_app/core/data/posts/apis/posts_api_functions.dart';
import 'package:flutter_post_app/core/data/posts/repositories/posts_api_repository.dart';
import 'package:flutter_post_app/screens/pages/auth/login_screen.dart';
import 'package:flutter_post_app/screens/pages/posts/main_layout_screen.dart';
import 'package:flutter_post_app/theme/app_theme.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'core/blocs/auth_bloc/auth_bloc.dart';
import 'core/blocs/auth_bloc/auth_event.dart';
import 'core/blocs/auth_bloc/auth_state.dart';
import 'core/blocs/posts_bloc/posts_bloc.dart';
import 'core/config/app_config.dart';
import 'core/data/auth/repositories/auth_api_reposotory.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();

  runApp(MyApp(config: config));
}

class MyApp extends StatelessWidget {
  final AppConfig config;

  const MyApp ({super.key, required this.config});

  @override
  Widget build(BuildContext context) {

    final httpClient = http.Client();
    const secureStorage = FlutterSecureStorage();

    final authAPIFunctionsData = AuthAPIFunctionsData(
      client: httpClient,
      baseUrl: config.apiBaseUrl,
    );

    final authLocalData = AuthLocalDataFunctions(
      secureStorage: secureStorage,
    );

    final authRepository = AuthAPIRepository(
      authAPIFunctionsData: authAPIFunctionsData,
      authLocalData: authLocalData,
    );

    final postsRemoteDataSource = PostsAPIFunctionsData(
      client: httpClient,
      baseUrl: config.apiBaseUrl,
    );
    final postsRepository = PostsAPIRepository(
      postsAPIFunctions: postsRemoteDataSource,
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppConfig>.value(value: config),
        RepositoryProvider<AuthAPIRepository>.value(value: authRepository),
        RepositoryProvider<PostsAPIRepository>.value(value: postsRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (_) => AuthBloc(authRepository: authRepository)
              ..add(AuthCheckRequested()),
          ),
          BlocProvider<PostsBloc>(
            create: (_) => PostsBloc(
              postsRepository: postsRepository,
              limit: config.paginationLimit,
              debounceMs: config.searchBounceMS,
            ),
          ),
        ],
        child: MaterialApp(
          title: 'Flutter Post App (${config.environmentName})',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const AuthWrapper(),
        ),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {

  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading || state is AuthInitial) {
          return const Scaffold(
            backgroundColor: AppTheme.surface,
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.primary1),
            ),
          );
        }

        if (state is Authenticated) {
          return MainLayoutScreen(user: state.user);
        }

        return const LoginScreen();
      },
    );
  }
}

