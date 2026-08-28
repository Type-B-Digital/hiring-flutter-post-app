import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:news_bay/library.dart';
import 'package:news_bay/views/dashboard/dashboard_screen.dart';
import 'package:news_bay/views/login/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    UserModel? user;
    try {
      user = await AuthService.instance.tryRestoreSession().timeout(
        const Duration(seconds: 5),
      );
    } catch (_) {
      user = null;
    }

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => user != null ? const DashboardScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.loginGradient),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              SvgPicture.asset(AppImage.newsBay, width: 56, height: 56),
              const AppText("NewsBay", style: AppTextStyle.text32),
            ],
          ),
        ),
      ),
    );
  }
}
