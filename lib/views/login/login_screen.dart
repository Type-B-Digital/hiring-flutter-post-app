import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:news_bay/library.dart';
import 'package:news_bay/views/dashboard/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _authError;
  bool _isChecked = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  Future<void> _handleLogin() async {
    setState(() => _authError = null);

    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) return;

    setState(() => _isLoading = true);

    try {
      await AuthService.instance.login(
        username: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login successful')),
      );
      //* Navigate onSuccess
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } on ApiException catch (e) {
      setState(() => _authError = e.message);
    } catch (_) {
      setState(() => _authError = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleSignUpTap() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sign up is coming soon')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            spacing: 28,
            children: [
              Container(
                width: double.infinity,
                height: 308 + Layout.screenTopPadding(context),
                decoration: const BoxDecoration(gradient: AppColors.loginGradient),
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: .end,
                  children: [
                    SvgPicture.asset(AppImage.newsBay, width: 32, height: 32),
                    const AppText("NewsBay", style: AppTextStyle.text32),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsetsGeometry.symmetric(horizontal: 20),
                child: Column(
                  spacing: 20,
                  children: [
                    const AppText("Welcome Back", style: AppTextStyle.text32Bk),
                    Column(
                      spacing: 12,
                      children: [
                        CustomTextField(
                          controller: _emailController,
                          hintText: 'Username',
                          keyboardType: TextInputType.text,
                          validator: _validateUsername,
                        ),

                        CustomTextField(
                          controller: _passwordController,
                          hintText: 'Password',
                          isPassword: true,
                          validator: _validatePassword,
                        ),

                        if (_authError != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _authError!,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _isChecked,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              activeColor: AppColors.primary1,
                              visualDensity: VisualDensity.compact,
                              onChanged: (bool? newValue) =>
                                  setState(() => _isChecked = newValue ?? false),
                            ),
                            const AppText(
                              "Remember me",
                              style: AppTextStyle.text14Bk,
                              fontWeight: AppFontWeight.light,
                              color: AppColors.secondary,
                            ),
                          ],
                        ),
                        const AppText(
                          "Forgot password?",
                          style: AppTextStyle.text14Bk,
                          fontWeight: AppFontWeight.light,
                          color: AppColors.primary1,
                        ),
                      ],
                    ),
                    _isLoading
                        ? const SizedBox(
                            height: 52,
                            child: Center(
                              child: SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary1,
                                ),
                              ),
                            ),
                          )
                        : PrimaryButton(text: "Login", onTap: _handleLogin),
                    const AppText(
                      "OR",
                      style: AppTextStyle.text16Bk,
                      fontWeight: AppFontWeight.light,
                      color: AppColors.secondary,
                    ),
                    PrimaryButton(
                      text: "Login with Google",
                      svgImage: AppImage.google,
                      buttonColor: AppColors.white,
                      textColor: AppColors.secondary,
                      borderColor: AppColors.line,
                      textWeight: AppFontWeight.medium,
                      onTap: _isLoading ? () {} : () {},
                    ),
                    Row(
                      spacing: 8,
                      mainAxisAlignment: .center,
                      children: [
                        const AppText(
                          "Not a member?",
                          style: AppTextStyle.text16Bk,
                          fontWeight: AppFontWeight.light,
                          color: AppColors.secondary,
                        ),
                        GestureDetector(
                          onTap: _handleSignUpTap,
                          child: const AppText(
                            "Sign up",
                            style: AppTextStyle.text16Bk,
                            fontWeight: AppFontWeight.light,
                            color: AppColors.primary1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
