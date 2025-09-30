
import 'package:architrack/view/auth.dart';
import 'package:architrack/view/sign_in.dart';
import 'package:architrack/view/reset_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/api_service.dart';

class AuthController2 extends GetxController {
  final ApiService apiService;

  AuthController2(this.apiService);

  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  var isLoading = false.obs;
  String verifiedEmail = '';
  String resetToken = '';
  Future<bool> sendResetLink(String email) async {
    try {
      isLoading.value = true;

      final response = await apiService.post(
        '/auth/forgot-password',
        {'email': email},
        authRequired: false,
      );

      if (response['message'] != null) {
        verifiedEmail = email;
        Get.snackbar("تم", "تم إرسال رابط إعادة التعيين إلى $email");
        return true;
      } else {
        Get.snackbar("خطأ", "لم يتم العثور على هذا البريد");
        return false;
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء الإرسال");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resetPassword() async {
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (password.isEmpty || confirmPassword.isEmpty) {
      Get.snackbar("خطأ", "جميع الحقول مطلوبة");
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar("خطأ", "كلمتا المرور غير متطابقتين");
      return;
    }

    if (password.length < 6) {
      Get.snackbar("خطأ", "كلمة المرور يجب أن تكون 6 أحرف على الأقل");
      return;
    }

    try {
      isLoading.value = true;

      final response = await apiService.post(
        '/auth/reset-password',
        {
          'email': verifiedEmail,
          'reset_token': resetToken,
          'password': password,
          'password_confirmation': confirmPassword,
        },
        authRequired: false,
      );

      if (response['success'] == true) {
        Get.snackbar("تم", "تمت إعادة تعيين كلمة المرور بنجاح");
        Get.offAll(() => AuthView());
      } else {
        Get.snackbar("خطأ", response['message'] ?? "فشل في إعادة التعيين");
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء تغيير كلمة المرور");
      print("❌ Reset Password Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

void verifyCode(String code) async {
  if (verifiedEmail.isEmpty) {
    Get.snackbar('خطأ', 'البريد الإلكتروني غير معروف.');
    return;
  }

  print('📧 Trying to verify: $code for $verifiedEmail');

  isLoading.value = true;

  try {
    final response = await apiService.post(
      '/auth/verify-reset-code',
      {
        'email': verifiedEmail,
        'code': code,
      },
      authRequired: false,
    );

    print('🔁 Server response: $response');

    if (response['success'] == true &&
        response['data'] != null &&
        response['data']['reset_token'] != null) {
      resetToken = response['data']['reset_token'];
      Get.snackbar('تم', 'تم التحقق بنجاح');
      Get.to(() => ResetPasswordScreen());
    } else {
      Get.snackbar('خطأ', response['message'] ?? 'رمز التحقق غير صحيح أو منتهي');
    }
  } catch (e) {
    print('❌ Error during verifyCode: $e');
    Get.snackbar('خطأ', 'حدث خطأ أثناء التحقق من الرمز');
  } finally {
    isLoading.value = false;
  }
}



  void resendEmail(String email) async {
    try {
      isLoading.value = true;

      final response = await apiService.post(
        '/auth/resend-code',
        {'email': email},
        authRequired: false,
      );

      if (response['success'] == true) {
        Get.snackbar(
          'تم الإرسال',
          'تم إرسال كود جديد إلى $email',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFFCA28),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar("خطأ", "لم نتمكن من إرسال الرمز مرة أخرى");
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء إعادة الإرسال");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
