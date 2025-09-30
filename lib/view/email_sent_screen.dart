import 'package:architrack/controller/controller_auth.dart';
import 'package:architrack/view/auth.dart';
import 'package:architrack/view/sign_in.dart';
import 'package:architrack/view/verify_email_screen.dart';
import 'package:architrack/widget/buttom.dart';
import 'package:architrack/widget/textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmailSentScreen extends StatelessWidget {
  EmailSentScreen({super.key});

  final emailController = TextEditingController();
  final controller = Get.find<AuthController2>();

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 30),
            child: Column(
              children: [
                const SizedBox(height: 80),
                const CircleAvatar(
                  radius: 100,
                  backgroundImage: AssetImage('assets/img5.jpg'),
                ),
                const SizedBox(height: 32),
                 Text(
                  'Forgot Password'.tr,
                  style: TextStyle(
                    color: Color.fromARGB(255, 133, 105, 145),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                 Text(
                  'Enter your email address below to receive a verification code.'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color.fromARGB(255, 126, 125, 125),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 24),

                Form(
                  key: _formKey,
                  child: TextFieldWidget(
                    text: 'Email'.tr,
                    controller: emailController,
                    icon: const Icon(Icons.email),
                    fieldType: 'email',
                  ),
                ),

                const SizedBox(height: 24),

                Obx(() {
                  return ButtonWidget(
                    text: controller.isLoading.value ? 'Sending...' : 'Send',
                    icon: controller.isLoading.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send, size: 20, color: Colors.white),
                    onTap: controller.isLoading.value
                        ? null
                        : () async {
                            if (!_formKey.currentState!.validate()) return;

                            final email = emailController.text.trim();
                            final success = await controller.sendResetLink(email);

                            if (success) {
                              Get.to(() => VerifyEmailScreen(), arguments: email);
                            } else {
                              Get.snackbar(
                                'فشل',
                                'تعذر إرسال رابط التحقق. حاول مرة أخرى.',
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                                snackPosition: SnackPosition.BOTTOM,
                              );
                            }
                          },
                  );
                }),

                const SizedBox(height: 20),

                TextButton(
                  onPressed: () => Get.to(()=>AuthView()),
                  child:  Text(
                    'Back to Sign In'.tr,
                    style: TextStyle(color: Color.fromARGB(255, 133, 105, 145)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
