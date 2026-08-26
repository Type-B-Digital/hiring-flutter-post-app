import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:newsbay/core/constants/app_assets.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/presentation/widgets/custom_text_field.dart';
import 'package:newsbay/core/presentation/widgets/primary_button.dart';
import 'package:newsbay/core/presentation/widgets/social_outline_button.dart';
import 'package:newsbay/core/theme/app_colors.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_event.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_state.dart';
import 'package:newsbay/features/auth/presentation/pages/register_page.dart';
import 'package:newsbay/features/posts/presentation/pages/dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController(text: 'emilys');
  final _passwordController = TextEditingController(text: 'emilyspass');
  final _obscurePassword = ValueNotifier<bool>(true);
  final _rememberMe = ValueNotifier<bool>(false);

  void _onLoginTapped() {
    FocusScope.of(context).unfocus();
    final username = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.errorEmptyFields),
          backgroundColor: AppColors.critical,
        ),
      );
      return;
    }

    context.read<AuthBloc>().add(
      AuthLoginRequested(username: username, password: password),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _obscurePassword.dispose();
    _rememberMe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const DashboardPage()),
            );
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.critical,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          child: SizedBox(
            height: screenHeight,
            child: Column(
              children: [
                _buildHeaderGradient(screenHeight),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.spacingXl,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppDimens.spacingXxl),
                        const Text(
                          AppStrings.loginTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppDimens.fontTitle,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppDimens.spacingXxl),
                        CustomTextField(
                          controller: _emailController,
                          hintText: AppStrings.emailHint,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: AppDimens.spacingLg),
                        ValueListenableBuilder<bool>(
                          valueListenable: _obscurePassword,
                          builder: (context, obscure, _) {
                            return CustomTextField(
                              controller: _passwordController,
                              hintText: AppStrings.passwordHint,
                              obscureText: obscure,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscure
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.secondary,
                                  size: AppDimens.iconMd,
                                ),
                                onPressed: () {
                                  _obscurePassword.value =
                                      !_obscurePassword.value;
                                },
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppDimens.spacingLg),
                        _buildRememberForgotRow(),
                        const SizedBox(height: AppDimens.spacingXl),
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            return PrimaryButton(
                              text: AppStrings.login,
                              isLoading: state is AuthLoading,
                              onPressed: _onLoginTapped,
                            );
                          },
                        ),
                        const SizedBox(height: AppDimens.spacingXl),
                        const Center(
                          child: Text(
                            AppStrings.or,
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: AppDimens.fontBody,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppDimens.spacingXl),
                        const SocialOutlineButton(
                          text: AppStrings.loginWithGoogle,
                          iconAsset: AppAssets.iconGoogle,
                        ),
                        const SizedBox(height: AppDimens.spacingXl),
                        _buildSignUpRow(context),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToRegister(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const RegisterPage()));
  }

  Widget _buildHeaderGradient(double screenHeight) {
    return Container(
      height: screenHeight * AppDimens.loginHeaderRatio,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primary1, AppColors.gradientDark],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SvgPicture.asset(
            AppAssets.iconNewsbay,
            height: AppDimens.iconXl,
            width: AppDimens.iconXl,
            colorFilter: const ColorFilter.mode(
              AppColors.white,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: AppDimens.spacingXs),
          const Text(
            AppStrings.appTitle,
            style: TextStyle(
              color: AppColors.white,
              fontSize: AppDimens.fontTitle,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimens.spacingXxl),
        ],
      ),
    );
  }

  Widget _buildRememberForgotRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SizedBox(
              height: AppDimens.iconLg,
              width: AppDimens.iconLg,
              child: ValueListenableBuilder<bool>(
                valueListenable: _rememberMe,
                builder: (context, remember, _) {
                  return Checkbox(
                    value: remember,
                    onChanged: (val) {
                      _rememberMe.value = val ?? false;
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    ),
                    side: const BorderSide(color: AppColors.secondary),
                    activeColor: AppColors.primary1,
                  );
                },
              ),
            ),
            const SizedBox(width: AppDimens.spacingSm),
            const Text(
              AppStrings.rememberMe,
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: AppDimens.fontBodySm,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            AppStrings.forgotPassword,
            style: TextStyle(
              color: AppColors.primary1,
              fontSize: AppDimens.fontBodySm,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          AppStrings.notAMember,
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: AppDimens.fontBody,
          ),
        ),
        TextButton(
          onPressed: () => _navigateToRegister(context),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            AppStrings.signUp,
            style: TextStyle(
              color: AppColors.primary1,
              fontSize: AppDimens.fontBody,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
