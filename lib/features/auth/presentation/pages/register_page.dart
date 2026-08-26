import 'package:flutter/material.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/presentation/widgets/primary_button.dart';
import 'package:newsbay/core/theme/app_colors.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: AppDimens.iconMd,
            color: AppColors.onSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          AppStrings.signUp,
          style: TextStyle(
            fontSize: AppDimens.fontHeadline,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.spacingXl,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.line,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.app_registration_rounded,
                    size: AppDimens.iconXl,
                    color: AppColors.primary1,
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.spacingXl),
              const Text(
                AppStrings.comingSoon,
                style: TextStyle(
                  fontSize: AppDimens.fontTitle,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: AppDimens.spacingMd),
              const Text(
                AppStrings.registerComingSoon,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppDimens.fontBody,
                  color: AppColors.secondary,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              PrimaryButton(
                text: AppStrings.backToLogin,
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: AppDimens.spacingXl),
            ],
          ),
        ),
      ),
    );
  }
}
