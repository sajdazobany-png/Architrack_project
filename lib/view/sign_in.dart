import 'package:architrack/view/email_sent_screen.dart';
import 'package:architrack/view/reset_password_screen.dart';
import 'package:architrack/widget/buttom.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/auth_controller.dart';
import '../widget/textfield.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final RxBool isPasswordVisible = false.obs;
  final RxBool isChecked = false.obs;

  late AuthController authController;

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void onLogin() {
    authController.emailController.text = emailController.text.trim();
    authController.passwordController.text = passwordController.text.trim();
    authController.loginUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),

                TextFieldWidget(
                  text: 'Email'.tr,
                  controller: emailController,
                  fieldType: 'email',
                  icon: const Icon(Icons.email),
                ),

                Obx(() => TextFieldWidget(
                      text: 'Password'.tr,
                      controller: passwordController,
                      obscureText: !isPasswordVisible.value,
                      fieldType: 'password',
                      icon: IconButton(
                        icon: Icon(
                          isPasswordVisible.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.amber.shade600,
                        ),
                        onPressed: () {
                          isPasswordVisible.value = !isPasswordVisible.value;
                        },
                      ),
                    )),

                Obx(() => Row(
                      children: [
                        Checkbox(
                          value: isChecked.value,
                          onChanged: (v) {
                            if (v != null) isChecked.value = v;
                          },
                          fillColor:
                              MaterialStateProperty.all(Colors.amber[600]),
                        ),
                         Text('Remember me'),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            Get.to(EmailSentScreen());
                          },
                          child: Text(
                            'Forgot password?'.tr,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.amber[600],
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ],
                    )),

                const SizedBox(height: 20),

                Obx(() {
                  return authController.isLoading.value
                      ? SizedBox(
                    height: 50, // نفس ارتفاع الزر
                    width: double.infinity,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.amber, // اللون الذي تريده
                        strokeWidth: 3, // سمك الدائرة
                      ),
                    ),
                  )
                      : ButtonWidget(
                    text: 'SIGN IN'.tr,
                    onTap: onLogin,
                    backgroundColor: Colors.amber[600],
                    icon: const Icon(Icons.login, color: Colors.white),
                  );
                })

              ],
            ),
          ),
        ),
      ),
    );
  }
}
