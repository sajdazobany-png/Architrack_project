import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TextFieldWidget extends StatelessWidget {
  final String text;
  final Widget? icon;
  final void Function(String)? onChanged;
  final TextEditingController? controller;
  final bool obscureText;

 
  final String? Function(String?)? validator;


  final String? fieldType;

  const TextFieldWidget({
    Key? key,
    required this.text,
    this.icon,
    this.onChanged,
    this.controller,
    this.obscureText = false,
    this.validator,
    this.fieldType,
  }) : super(key: key);


  String? _defaultValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '$text مطلوب';
    }

    if (fieldType == 'email' && !GetUtils.isEmail(value.trim())) {
      return 'صيغة الإيميل غير صحيحة';
    }

    if (fieldType == 'password' && value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        onChanged: onChanged,
        cursorColor: Colors.amber.shade600,
        style: TextStyle(color: Colors.amber.shade600),
        validator: validator ?? _defaultValidator, 
        decoration: InputDecoration(
          labelText: text,
          labelStyle: MaterialStateTextStyle.resolveWith((states) {
            return states.contains(MaterialState.focused)
                ? TextStyle(color: Colors.amber.shade600, fontWeight: FontWeight.w600)
                : const TextStyle(color: Colors.grey);
          }),
          suffixIcon: icon,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.amber.shade600, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
      ),
    );
  }
}
