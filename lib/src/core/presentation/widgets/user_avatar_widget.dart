import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';
import 'package:news_bay/src/core/services/app_services.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_bloc.dart';

class UserAvatarWidget extends StatelessWidget {
  final double size;

  const UserAvatarWidget({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    var user = context.watch<AuthBloc>().state.user;
    var imageUrl = user?.image;
    final initials = AppServices.getInitials(
      "${user?.firstName ?? ""} ${user?.lastName ?? ""}",
    );
    final hasImage = imageUrl != null && imageUrl.trim().isNotEmpty;
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        image: hasImage ? DecorationImage(image: NetworkImage(imageUrl)) : null,
        shape: BoxShape.circle,
        color: hasImage ? null : AppColors.surface,
      ),
      clipBehavior: Clip.hardEdge,
      child: hasImage
          ? null
          : Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
    );
  }
}
