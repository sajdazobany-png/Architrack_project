import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String? hintText;
  final IconData? icon;
  final TextEditingController? controller;
  final bool obscureText;

  const CustomTextField({
    Key? key,
    this.hintText,
    this.icon,
    this.controller,
    this.obscureText = false, 
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText, 
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: Colors.grey) : null,
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color.fromARGB(255, 126, 125, 125),
          fontSize: 17,
        ),
        filled: true,
        fillColor: Colors.white12,
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.white,
          ),
        ),
        border: const OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.white,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(
            color: Color.fromARGB(255, 126, 125, 125),
            width: 2.0,
          ),
        ),
      ),
    );
  }
}
