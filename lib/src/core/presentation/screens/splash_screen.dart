import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_bay/src/core/presentation/snack_bars/custom.snackbar.dart';
import 'package:news_bay/src/core/router/route.constants.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_bloc.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_state.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            RouteConstants.mainScreen,
            (route) => false,
          );
        } else if (state.status == AuthStatus.unauthenticated) {
          if (state.errorMessage != null) {
            customSnackBar(context, state.errorMessage ?? "");
          }

          Navigator.of(context).pushNamedAndRemoveUntil(
            RouteConstants.loginScreen,
            (route) => false,
          );
        }
      },
      child: const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
