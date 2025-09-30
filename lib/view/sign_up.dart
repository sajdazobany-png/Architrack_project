import 'package:architrack/widget/buttom.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/auth_controller.dart';
import '../widget/textfield.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController addressController = TextEditingController(); // جديد
  final TextEditingController cityController = TextEditingController();    // جديد

  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;

  late AuthController authController;

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    mobileController.dispose();   // جديد
    addressController.dispose();  // جديد
    cityController.dispose();     // جديد
    super.dispose();
  }

  void onRegister() {
    authController.nameController.text = nameController.text.trim();
    authController.emailController.text = emailController.text.trim();
    authController.passwordController.text = passwordController.text.trim();
    authController.confirmPasswordController.text = confirmPasswordController.text.trim();
    // أضف القيم الجديدة
    authController.mobileController.text = mobileController.text.trim();
    authController.addressController.text = addressController.text.trim();
    authController.cityController.text = cityController.text.trim();
    authController.registerUser();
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
                TextFieldWidget(
                  text: 'Name'.tr,
                  controller: nameController,
                  icon: const Icon(Icons.person),
                ),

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
                Obx(() => TextFieldWidget(
                      text:'Confirm password'.tr,
                      controller: confirmPasswordController,
                      obscureText: !isConfirmPasswordVisible.value,
                      icon: IconButton(
                        icon: Icon(
                          isConfirmPasswordVisible.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.amber.shade600,
                        ),
                        onPressed: () {
                          isConfirmPasswordVisible.value =
                              !isConfirmPasswordVisible.value;
                        },
                      ),
                    )),

                TextFieldWidget(
                  text: 'phone number'.tr,
                  controller: mobileController,
                  fieldType: 'phone',
                  icon: const Icon(Icons.phone),
                ),

                TextFieldWidget(
                  text: 'address'.tr,
                  controller: addressController,
                  icon: const Icon(Icons.home),
                ),

                TextFieldWidget(
                  text: 'city'.tr,
                  controller: cityController,
                  icon: const Icon(Icons.location_city),
                ),
                const SizedBox(height: 20),
                Obx(() => authController.isLoading.value
                    ? const Center(child:CircularProgressIndicator(color: Colors.amber))
                    : ButtonWidget(
                        text:'SIGN UP'.tr,
                        onTap: onRegister,
                        backgroundColor: Colors.amber[600],
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


