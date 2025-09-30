import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:architrack/controller/controller_auth.dart';
import 'package:architrack/widget/textfield.dart';
import 'package:architrack/widget/buttom.dart';

class ResetPasswordScreen extends GetView<AuthController2> {
  ResetPasswordScreen({Key? key}) : super(key: key);

  final RxBool _obscurePassword = true.obs;
  final RxBool _obscureConfirmPassword = true.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFF8E1),
              Color(0xFFFFE082),
              Color(0xFFFFCA28),
              Color(0xFFFFB300),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 90),
              const CircleAvatar(
                radius: 120,
                backgroundImage: AssetImage('assets/img7.jpg'),
              ),
              const SizedBox(height: 15),
               Text(
                'Reset your password'.tr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Obx(() => TextFieldWidget(
                    text: 'Enter new password'.tr,
                    controller: controller.passwordController,
                    obscureText: _obscurePassword.value,
                    fieldType: 'password',
                    icon: IconButton(
                      icon: Icon(
                        _obscurePassword.value
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.amber.shade600,
                      ),
                      onPressed: () {
                        _obscurePassword.value = !_obscurePassword.value;
                      },
                    ),
                  )),
              const SizedBox(height: 15),
              Obx(() => TextFieldWidget(
                    text: 'Confirm password'.tr,
                    controller: controller.confirmPasswordController,
                    obscureText: _obscureConfirmPassword.value,
                    fieldType: 'password',
                    icon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword.value
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.amber.shade600,
                      ),
                      onPressed: () {
                        _obscureConfirmPassword.value =
                            !_obscureConfirmPassword.value;
                      },
                    ),
                  )),
              const SizedBox(height: 30),
              Obx(() {
                return controller.isLoading.value
                    ? const  CircularProgressIndicator(color: Colors.amber)
                    : ButtonWidget(
                        text: 'Change Password'.tr,
                        onTap: () => controller.resetPassword(),
                      );
              }),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
