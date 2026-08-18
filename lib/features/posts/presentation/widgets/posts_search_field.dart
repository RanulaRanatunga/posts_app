import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class PostsSearchField extends StatefulWidget {
  const PostsSearchField({required this.onChanged, this.initialValue = '', super.key});

  final ValueChanged<String> onChanged;
  final String initialValue;

  @override
  State<PostsSearchField> createState() => _PostsSearchFieldState();
}

class _PostsSearchFieldState extends State<PostsSearchField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      style: AppTextStyles.input,
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        hintText: 'Search posts ...',
        prefixIcon: Icon(
          Icons.search_rounded,
          color: AppColors.placeholder,
          size: 19.r,
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 42.w, minHeight: 20.h),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              onPressed: _clear,
              tooltip: 'Clear search',
              icon: Icon(
                Icons.close_rounded,
                color: AppColors.placeholder,
                size: 18.r,
              ),
            );
          },
        ),
      ),
    );
  }
}
