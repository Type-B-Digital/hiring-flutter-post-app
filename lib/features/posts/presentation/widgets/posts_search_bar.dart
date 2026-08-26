import 'package:flutter/material.dart';
import 'package:newsbay/core/config/app_config.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/theme/app_colors.dart';
import 'package:newsbay/core/utils/debouncer.dart';

class PostsSearchBar extends StatefulWidget {
  final ValueChanged<String> onSearchChanged;
  final String hintText;
  final TextEditingController? controller;

  const PostsSearchBar({
    super.key,
    required this.onSearchChanged,
    this.hintText = AppStrings.searchHint,
    this.controller,
  });

  @override
  State<PostsSearchBar> createState() => _PostsSearchBarState();
}

class _PostsSearchBarState extends State<PostsSearchBar> {
  late final TextEditingController _controller;
  late final bool _isInternalController;
  final _debouncer = Debouncer.fromMilliseconds(AppConfig.searchDebounceMs);
  final _hasText = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _isInternalController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _hasText.value = _controller.text.isNotEmpty;
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _hasText.dispose();
    if (_isInternalController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value) {
    _hasText.value = value.isNotEmpty;
    _debouncer.run(() {
      widget.onSearchChanged(value);
    });
  }

  void _onClear() {
    _controller.clear();
    _hasText.value = false;
    widget.onSearchChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      style: const TextStyle(
        fontSize: AppDimens.fontBody,
        color: AppColors.onSurface,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        hintText: widget.hintText,
        hintStyle: const TextStyle(
          color: AppColors.secondary,
          fontSize: AppDimens.fontBody,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.secondary,
          size: AppDimens.iconMd,
        ),
        suffixIcon: ValueListenableBuilder<bool>(
          valueListenable: _hasText,
          builder: (context, hasText, _) {
            if (!hasText) return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(
                Icons.close_rounded,
                size: AppDimens.iconSm,
                color: AppColors.secondary,
              ),
              onPressed: _onClear,
            );
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spacingLg,
          vertical: AppDimens.spacingMd,
        ),
      ),
    );
  }
}
