import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final String hint;
  final IconData prefixIcon;
  final bool isPassword;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  const CustomTextField({super.key, required this.hint, required this.prefixIcon,
    this.isPassword = false, this.controller, this.validator, this.keyboardType = TextInputType.text});

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: widget.isPassword && _obscure,
    keyboardType: widget.keyboardType,
    validator: widget.validator,
    style: const TextStyle(fontFamily: "Poppins", fontSize: 14, color: AppColors.textPrimary),
    decoration: InputDecoration(
      hintText: widget.hint,
      prefixIcon: Icon(widget.prefixIcon, color: AppColors.textSecondary, size: 20),
      suffixIcon: widget.isPassword ? IconButton(
        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textSecondary, size: 20),
        onPressed: () => setState(() => _obscure = !_obscure),
      ) : null,
    ),
  );
}
