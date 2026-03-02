import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final bool isPassword;
  final TextEditingController? controller; //*

  const CustomTextField({
    super.key,
    required this.hintText,
    this.isPassword = false,
    this.controller, //*
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), 
      child: TextField(
        controller: controller, //*
        obscureText: isPassword,
        style: TextStyles.inputText.copyWith(color: AppColors.darkText), 
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: TextStyles.inputText,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
