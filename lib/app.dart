import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_bay/src/core/config/app_config.dart';
import 'package:news_bay/src/core/di/injector.dart';
import 'package:news_bay/src/core/presentation/screens/main_screen.dart';
import 'package:news_bay/src/core/presentation/screens/splash_screen.dart';
import 'package:news_bay/src/core/router/route.constants.dart';
import 'package:news_bay/src/core/router/route.dart';
import 'package:news_bay/src/core/services/global_key_services.dart';
import 'package:news_bay/src/core/theme/light_theme.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_bloc.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_event.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_bloc.dart';

class NewsBayApp extends StatelessWidget {
  const NewsBayApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthBloc>()..add(AuthCheckRequested())),
        BlocProvider(create: (_) => sl<PostsBloc>()),
        BlocProvider(create: (_) => sl<PostDetailBloc>()),
      ],
      child: MaterialApp(
        navigatorKey: sl<GlobalKeyServices>().navigatorKey,
        scaffoldMessengerKey: sl<GlobalKeyServices>().messengerKey,
        title: 'NewsBay',
        debugShowCheckedModeBanner: !AppConfig.isProduction,
        theme: LightTheme.getTheme,
        initialRoute: RouteConstants.splashScreen,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
