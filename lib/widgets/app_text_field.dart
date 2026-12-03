import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Outlined text field with trailing Figma asset icon matching the auth forms.
class AppTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final String? suffixAsset;
  final IconData? suffixIcon;
  final TextInputType keyboardType;
  final bool isPassword;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.suffixAsset,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.validator,
    this.textInputAction = TextInputAction.next,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;

  Widget _buildIcon() {
    if (widget.suffixAsset != null) {
      return Padding(
        padding: const EdgeInsets.all(14),
        child: Image.asset(
          widget.suffixAsset!,
          width: 20,
          height: 20,
          fit: BoxFit.contain,
        ),
      );
    }
    return Icon(
      widget.suffixIcon ?? Icons.circle_outlined,
      color: AppColors.textSecondary,
      size: 20,
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: widget.isPassword ? _obscure : false,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      decoration: InputDecoration(
        hintText: widget.hintText,
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: widget.suffixAsset != null
                    ? Opacity(
                        opacity: _obscure ? 1.0 : 0.45,
                        child: Image.asset(
                          widget.suffixAsset!,
                          width: 20,
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                      )
                    : Icon(
                        _obscure
                            ? (widget.suffixIcon ?? Icons.lock_outline)
                            : Icons.lock_open_outlined,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : _buildIcon(),
      ),
    );
  }
}
